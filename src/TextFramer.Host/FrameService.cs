using System;
using System.Collections.Generic;
using System.Globalization;
#if ZWCAD
using ZwSoft.ZwCAD.DatabaseServices;
using ZwSoft.ZwCAD.Geometry;
#else
using Autodesk.AutoCAD.DatabaseServices;
using Autodesk.AutoCAD.Geometry;
#endif
using TextFramer.Core;
using TextFramer.Core.Geometry;

namespace TextFramer.Host
{
    /// <summary>
    /// All database work for the text frames lives here. It is deliberately
    /// CAD-host agnostic: the same logic runs on AutoCAD and ZWCAD.
    /// </summary>
    internal static class FrameService
    {
        private static bool _suppressed;

        public static bool IsSuppressed
        {
            get { return _suppressed; }
        }

        public static void SuppressAutoUpdate()
        {
            _suppressed = true;
        }

        public static void ResumeAutoUpdate()
        {
            _suppressed = false;
        }

        public static string ReadTextLink(DBObject obj)
        {
            return ReadXDataString(obj, FrameLinkCodec.TextAppName);
        }

        public static string ReadFrameOwner(DBObject obj)
        {
            return ReadXDataString(obj, FrameLinkCodec.FrameAppName);
        }

        private static bool IsFrameOwnedBy(DBObject frame, Entity text)
        {
            if (frame == null || text == null)
            {
                return false;
            }

            string expected = FrameLinkCodec.EncodeFrameOwner(text.Handle.ToString());
            string actual = ReadFrameOwner(frame);
            return string.Equals(actual, expected, StringComparison.OrdinalIgnoreCase);
        }

        private static string ReadXDataString(DBObject obj, string appName)
        {
            if (obj == null)
            {
                return null;
            }

            try
            {
                using (ResultBuffer buffer = obj.GetXDataForApplication(appName))
                {
                    if (buffer == null)
                    {
                        return null;
                    }

                    TypedValue[] values = buffer.AsArray();
                    for (int i = 0; i < values.Length; i++)
                    {
                        if (values[i].TypeCode == 1000)
                        {
                            return values[i].Value as string;
                        }
                    }
                }
            }
            catch
            {
                // Erased or proxy objects may not expose XData.
            }

            return null;
        }

        public static bool ApplyFrame(
            Transaction transaction,
            Database database,
            Entity text,
            FrameStyle style,
            out ObjectId frameId,
            out ObjectId ownerId)
        {
            frameId = default(ObjectId);
            ownerId = default(ObjectId);

            FrameTarget target = TextTargetReader.BuildTarget(text);
            if (target == null)
            {
                return false;
            }

            FrameStyle effectiveStyle = (style ?? FrameStyle.CreateDefault()).Clone();
            effectiveStyle.Normalize();

            EnsureRegApp(transaction, database, FrameLinkCodec.TextAppName);
            EnsureRegApp(transaction, database, FrameLinkCodec.FrameAppName);

            string layer = ResolveLayer(transaction, database, text, effectiveStyle);
            FrameOutline outline = FrameLayoutEngine.Build(target, effectiveStyle);

            Polyline frame = null;
            string existingData = ReadTextLink(text);
            TextFrameLink existingLink;
            if (FrameLinkCodec.TryParseTextLink(existingData, out existingLink))
            {
                ObjectId existingId;
                if (TryFindObjectId(database, existingLink.FrameHandle, out existingId))
                {
                    DBObject existingObject = transaction.GetObject(existingId, OpenMode.ForRead, false);
                    Polyline existingFrame = existingObject as Polyline;

                    // Copied text keeps the source object's XData. Never reuse a
                    // frame that belongs to another text object, or editing the
                    // copy would drag the original frame away from its text.
                    if (existingFrame != null &&
                        !existingFrame.IsErased &&
                        IsFrameOwnedBy(existingFrame, text))
                    {
                        if (!existingFrame.IsWriteEnabled)
                        {
                            existingFrame.UpgradeOpen();
                        }

                        frame = existingFrame;
                        frameId = existingId;
                        ownerId = existingFrame.OwnerId;
                    }
                }
            }

            if (frame == null)
            {
                ownerId = text.OwnerId;
                BlockTableRecord owner = (BlockTableRecord)transaction.GetObject(ownerId, OpenMode.ForRead, false);
                if (!owner.IsLayout)
                {
                    return false;
                }

                if (!owner.IsWriteEnabled)
                {
                    owner.UpgradeOpen();
                }

                frame = new Polyline();
                frame.SetDatabaseDefaults(database);
                frame.Normal = Vector3d.ZAxis;
                frameId = owner.AppendEntity(frame);
                transaction.AddNewlyCreatedDBObject(frame, true);
            }

            UpdatePolyline(database, frame, outline, effectiveStyle, layer, target.Elevation);
            SetXData(frame, FrameLinkCodec.FrameAppName, FrameLinkCodec.EncodeFrameOwner(text.Handle.ToString()));
            SetXData(
                text,
                FrameLinkCodec.TextAppName,
                FrameLinkCodec.EncodeTextLink(new TextFrameLink(frame.Handle.ToString(), effectiveStyle)));

            return true;
        }

        public static void RefreshFrame(Database database, Entity text, TextFrameLink link)
        {
            if (text == null || link == null || link.Style == null)
            {
                return;
            }

            FrameTarget target = TextTargetReader.BuildTarget(text);
            if (target == null)
            {
                return;
            }

            FrameStyle style = link.Style.Clone();
            style.Normalize();
            FrameOutline outline = FrameLayoutEngine.Build(target, style);

            ObjectId frameId;
            bool frameFound = TryFindObjectId(database, link.FrameHandle, out frameId);

            using (Transaction transaction = database.TransactionManager.StartTransaction())
            {
                Polyline frame = null;
                if (frameFound)
                {
                    DBObject obj = transaction.GetObject(frameId, OpenMode.ForRead, false);
                    frame = obj as Polyline;
                    if (frame != null && (frame.IsErased || !IsFrameOwnedBy(frame, text)))
                    {
                        frame = null;
                    }
                }

                if (frame == null)
                {
                    // The frame was deleted, or this is copied text whose XData
                    // still points at the source text's frame. Build a frame that
                    // belongs to this text instead of stealing the old one.
                    bool wasSuppressed = _suppressed;
                    _suppressed = true;
                    try
                    {
                        if (!text.IsWriteEnabled)
                        {
                            text.UpgradeOpen();
                        }

                        ObjectId newFrameId;
                        ObjectId ownerId;
                        if (!ApplyFrame(transaction, database, text, style, out newFrameId, out ownerId))
                        {
                            transaction.Abort();
                            return;
                        }

                        transaction.Commit();
                    }
                    finally
                    {
                        _suppressed = wasSuppressed;
                    }

                    return;
                }

                if (!frame.IsWriteEnabled)
                {
                    frame.UpgradeOpen();
                }

                string layer = ResolveLayer(transaction, database, text, style);
                UpdatePolyline(database, frame, outline, style, layer, target.Elevation);
                transaction.Commit();
            }
        }

        public static void EraseLinkedFrame(Database database, TextFrameLink link, string textHandle)
        {
            if (link == null)
            {
                return;
            }

            ObjectId frameId;
            if (!TryFindObjectId(database, link.FrameHandle, out frameId))
            {
                return;
            }

            string expectedOwner = FrameLinkCodec.EncodeFrameOwner(textHandle ?? string.Empty);

            using (Transaction transaction = database.TransactionManager.StartTransaction())
            {
                DBObject obj = transaction.GetObject(frameId, OpenMode.ForRead, false);
                if (obj == null || obj.IsErased)
                {
                    transaction.Abort();
                    return;
                }

                string actualOwner = ReadFrameOwner(obj);
                if (!string.Equals(actualOwner, expectedOwner, StringComparison.OrdinalIgnoreCase))
                {
                    transaction.Abort();
                    return;
                }

                obj.UpgradeOpen();
                obj.Erase();
                transaction.Commit();
            }
        }

        public static bool RemoveFrame(Transaction transaction, Database database, Entity text)
        {
            string data = ReadTextLink(text);
            TextFrameLink link;
            if (!FrameLinkCodec.TryParseTextLink(data, out link))
            {
                return false;
            }

            ObjectId frameId;
            if (TryFindObjectId(database, link.FrameHandle, out frameId))
            {
                DBObject obj = transaction.GetObject(frameId, OpenMode.ForRead, false);
                if (obj != null && !obj.IsErased)
                {
                    string expectedOwner = FrameLinkCodec.EncodeFrameOwner(text.Handle.ToString());
                    if (string.Equals(ReadFrameOwner(obj), expectedOwner, StringComparison.OrdinalIgnoreCase))
                    {
                        obj.UpgradeOpen();
                        obj.Erase();
                    }
                }
            }

            ClearXData(text, FrameLinkCodec.TextAppName);
            return true;
        }

        public static bool TryFindObjectId(Database database, string handleText, out ObjectId objectId)
        {
            objectId = default(ObjectId);
            if (string.IsNullOrEmpty(handleText))
            {
                return false;
            }

            long value;
            if (!long.TryParse(handleText, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out value))
            {
                return false;
            }

            Handle handle = new Handle(value);
            if (!database.TryGetObjectId(handle, out objectId))
            {
                return false;
            }

            return !objectId.IsNull && !objectId.IsErased;
        }

        private static void EnsureRegApp(Transaction transaction, Database database, string name)
        {
            RegAppTable table = (RegAppTable)transaction.GetObject(database.RegAppTableId, OpenMode.ForRead, false);
            if (table.Has(name))
            {
                return;
            }

            if (!table.IsWriteEnabled)
            {
                table.UpgradeOpen();
            }

            RegAppTableRecord record = new RegAppTableRecord();
            record.Name = name;
            table.Add(record);
            transaction.AddNewlyCreatedDBObject(record, true);
        }

        private static string ResolveLayer(Transaction transaction, Database database, Entity text, FrameStyle style)
        {
            if (style.UseTextLayer || string.IsNullOrEmpty(style.FrameLayer))
            {
                return text.Layer;
            }

            string name = SanitizeLayerName(style.FrameLayer);
            LayerTable table = (LayerTable)transaction.GetObject(database.LayerTableId, OpenMode.ForRead, false);
            if (!table.Has(name))
            {
                if (!table.IsWriteEnabled)
                {
                    table.UpgradeOpen();
                }

                LayerTableRecord record = new LayerTableRecord();
                record.Name = name;
                table.Add(record);
                transaction.AddNewlyCreatedDBObject(record, true);
            }

            return name;
        }

        private static string SanitizeLayerName(string name)
        {
            if (string.IsNullOrEmpty(name))
            {
                return "TEXT-FRAME";
            }

            char[] invalid = new char[] { '<', '>', '/', '\\', '"', ':', ';', '?', '*', '|', ',', '=' };
            char[] characters = name.Trim().ToCharArray();
            for (int i = 0; i < characters.Length; i++)
            {
                if (char.IsControl(characters[i]) || Array.IndexOf(invalid, characters[i]) >= 0)
                {
                    characters[i] = '-';
                }
            }

            string sanitized = new string(characters).Trim();
            if (sanitized.Length == 0)
            {
                return "TEXT-FRAME";
            }

            if (sanitized.Length > FrameStyle.MaxLayerNameLength)
            {
                sanitized = sanitized.Substring(0, FrameStyle.MaxLayerNameLength).TrimEnd();
            }

            return sanitized;
        }

        private static void UpdatePolyline(
            Database database,
            Polyline frame,
            FrameOutline outline,
            FrameStyle style,
            string layer,
            double elevation)
        {
            while (frame.NumberOfVertices > 0)
            {
                frame.RemoveVertexAt(0);
            }

            frame.Normal = Vector3d.ZAxis;
            for (int i = 0; i < outline.Points.Count; i++)
            {
                Point2 point = outline.Points[i];
                frame.AddVertexAt(i, new Point2d(point.X, point.Y), 0.0, 0.0, 0.0);
            }

            frame.Closed = true;
            frame.Elevation = elevation;
            frame.Layer = layer;
            frame.ColorIndex = style.ColorIndex;

            if (style.LineWeightMm > 0.0)
            {
                int hundredths = (int)Math.Round(style.LineWeightMm * 100.0);
                frame.LineWeight = database.GetNearestLineWeight(hundredths);
            }
            else
            {
                frame.LineWeight = LineWeight.ByLayer;
            }
        }

        private static void SetXData(DBObject obj, string appName, string value)
        {
            List<TypedValue> values = new List<TypedValue>();
            TypedValue[] existing = null;

            using (ResultBuffer buffer = obj.XData)
            {
                if (buffer != null)
                {
                    existing = buffer.AsArray();
                }
            }

            if (existing != null)
            {
                bool skipping = false;
                for (int i = 0; i < existing.Length; i++)
                {
                    TypedValue item = existing[i];
                    if (item.TypeCode == 1001)
                    {
                        string name = item.Value as string;
                        skipping = string.Equals(name, appName, StringComparison.OrdinalIgnoreCase);
                        if (!skipping)
                        {
                            values.Add(item);
                        }
                    }
                    else if (!skipping)
                    {
                        values.Add(item);
                    }
                }
            }

            values.Add(new TypedValue(1001, appName));
            values.Add(new TypedValue(1000, value));
            obj.XData = new ResultBuffer(values.ToArray());
        }

        private static void ClearXData(DBObject obj, string appName)
        {
            List<TypedValue> values = new List<TypedValue>();
            TypedValue[] existing = null;

            using (ResultBuffer buffer = obj.XData)
            {
                if (buffer != null)
                {
                    existing = buffer.AsArray();
                }
            }

            if (existing == null)
            {
                return;
            }

            bool skipping = false;
            for (int i = 0; i < existing.Length; i++)
            {
                TypedValue item = existing[i];
                if (item.TypeCode == 1001)
                {
                    string name = item.Value as string;
                    skipping = string.Equals(name, appName, StringComparison.OrdinalIgnoreCase);
                    if (!skipping)
                    {
                        values.Add(item);
                    }
                }
                else if (!skipping)
                {
                    values.Add(item);
                }
            }

            if (values.Count == 0)
            {
                obj.XData = null;
            }
            else
            {
                obj.XData = new ResultBuffer(values.ToArray());
            }
        }
    }
}
