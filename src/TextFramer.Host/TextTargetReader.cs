using System;
using System.Collections.Generic;
#if ZWCAD
using ZwSoft.ZwCAD.ApplicationServices;
using ZwSoft.ZwCAD.DatabaseServices;
using ZwSoft.ZwCAD.EditorInput;
using ZwSoft.ZwCAD.Geometry;
#else
using Autodesk.AutoCAD.ApplicationServices;
using Autodesk.AutoCAD.DatabaseServices;
using Autodesk.AutoCAD.EditorInput;
using Autodesk.AutoCAD.Geometry;
#endif
using TextFramer.Core;
using TextFramer.Core.Geometry;

namespace TextFramer.Host
{
    internal sealed class TextSelectionInfo
    {
        public FrameStyle Style { get; set; }
        public string SampleText { get; set; }
        public int Count { get; set; }
        public double TextHeight { get; set; }
    }

    internal static class TextTargetReader
    {
        public static ObjectId[] SelectText(Document document)
        {
            Editor editor = document.Editor;

            PromptSelectionResult implied = editor.SelectImplied();
            if (implied.Status == PromptStatus.OK && implied.Value != null)
            {
                ObjectId[] impliedIds = FilterText(document.Database, implied.Value.GetObjectIds());
                if (impliedIds.Length > 0)
                {
                    return impliedIds;
                }
            }

            PromptSelectionOptions options = new PromptSelectionOptions();
            options.MessageForAdding = "\nSelect TEXT or MTEXT objects to frame: ";

            SelectionFilter filter = new SelectionFilter(new TypedValue[]
            {
                new TypedValue(0, "TEXT,MTEXT")
            });

            PromptSelectionResult result = editor.GetSelection(options, filter);
            if (result.Status != PromptStatus.OK || result.Value == null)
            {
                return new ObjectId[0];
            }

            return FilterText(document.Database, result.Value.GetObjectIds());
        }

        public static TextSelectionInfo Inspect(Database database, ObjectId[] ids, FrameStyle fallbackStyle)
        {
            TextSelectionInfo info = new TextSelectionInfo();
            info.Style = (fallbackStyle ?? FrameStyle.CreateDefault()).Clone();
            info.SampleText = "ROOM 101";
            info.TextHeight = 2.5;

            bool sampleFound = false;
            bool styleFound = false;

            using (Transaction transaction = database.TransactionManager.StartTransaction())
            {
                for (int i = 0; i < ids.Length; i++)
                {
                    DBObject obj = transaction.GetObject(ids[i], OpenMode.ForRead, false);
                    Entity entity = obj as Entity;
                    if (entity == null)
                    {
                        continue;
                    }

                    string content;
                    double height;
                    if (!TryReadText(entity, out content, out height))
                    {
                        continue;
                    }

                    info.Count++;

                    if (!sampleFound && !string.IsNullOrEmpty(content))
                    {
                        info.SampleText = content;
                        info.TextHeight = height;
                        sampleFound = true;
                    }

                    if (!styleFound)
                    {
                        string data = FrameService.ReadTextLink(entity);
                        TextFrameLink link;
                        if (FrameLinkCodec.TryParseTextLink(data, out link) && link.Style != null)
                        {
                            info.Style = link.Style.Clone();
                            styleFound = true;
                        }
                    }
                }

                transaction.Commit();
            }

            return info;
        }

        public static bool TryReadText(Entity entity, out string content, out double height)
        {
            content = string.Empty;
            height = 0.0;

            DBText text = entity as DBText;
            if (text != null)
            {
                content = text.TextString;
                height = text.Height;
                return true;
            }

            MText mtext = entity as MText;
            if (mtext != null)
            {
                try
                {
                    content = mtext.Text;
                }
                catch
                {
                    content = string.Empty;
                }

                if (string.IsNullOrEmpty(content))
                {
                    content = mtext.Contents;
                }

                height = mtext.TextHeight;
                return true;
            }

            return false;
        }

        public static FrameTarget BuildTarget(Entity entity)
        {
            string content;
            double height;
            if (!TryReadText(entity, out content, out height))
            {
                return null;
            }

            Extents3d extents;
            try
            {
                extents = entity.GeometricExtents;
            }
            catch
            {
                return null;
            }

            double width = extents.MaxPoint.X - extents.MinPoint.X;
            double extentHeight = extents.MaxPoint.Y - extents.MinPoint.Y;
            if (width <= 1e-9 || extentHeight <= 1e-9)
            {
                return null;
            }

            double rotation = 0.0;
            DBText text = entity as DBText;
            if (text != null)
            {
                rotation = text.Rotation;
            }

            MText mtext = entity as MText;
            if (mtext != null)
            {
                rotation = mtext.Rotation;
            }

            double centerX = (extents.MinPoint.X + extents.MaxPoint.X) * 0.5;
            double centerY = (extents.MinPoint.Y + extents.MaxPoint.Y) * 0.5;
            FrameTarget target = new FrameTarget(
                content,
                width,
                extentHeight,
                height,
                rotation,
                new Point2(centerX, centerY));
            target.Elevation = extents.MinPoint.Z;
            return target;
        }

        private static ObjectId[] FilterText(Database database, ObjectId[] ids)
        {
            List<ObjectId> result = new List<ObjectId>();
            if (ids == null || ids.Length == 0)
            {
                return result.ToArray();
            }

            using (Transaction transaction = database.TransactionManager.StartTransaction())
            {
                for (int i = 0; i < ids.Length; i++)
                {
                    if (ids[i].IsNull || ids[i].IsErased)
                    {
                        continue;
                    }

                    DBObject obj = transaction.GetObject(ids[i], OpenMode.ForRead, false);
                    if (obj is DBText || obj is MText)
                    {
                        if (!result.Contains(ids[i]))
                        {
                            result.Add(ids[i]);
                        }
                    }
                }

                transaction.Commit();
            }

            return result.ToArray();
        }
    }
}
