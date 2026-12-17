using System;
using System.Collections.Generic;
#if ZWCAD
using ZwSoft.ZwCAD.ApplicationServices;
using ZwSoft.ZwCAD.DatabaseServices;
using ZwSoft.ZwCAD.EditorInput;
using ZwSoft.ZwCAD.Runtime;
#else
using Autodesk.AutoCAD.ApplicationServices;
using Autodesk.AutoCAD.DatabaseServices;
using Autodesk.AutoCAD.EditorInput;
using Autodesk.AutoCAD.Runtime;
#endif
using TextFramer.Core;
using TextFramer.UI;

namespace TextFramer.Host
{
    /// <summary>
    /// The commands that are visible in the CAD command line.
    /// </summary>
    public static class Commands
    {
        [CommandMethod("TEXTFRAME")]
        public static void ShowFrameOptions()
        {
            Document document = Application.DocumentManager.MdiActiveDocument;
            if (document == null)
            {
                return;
            }

            Database database = document.Database;
            Editor editor = document.Editor;

            ObjectId[] ids = TextTargetReader.SelectText(document);
            if (ids.Length == 0)
            {
                editor.WriteMessage("\nText Framer: no TEXT or MTEXT objects were selected.");
                return;
            }

            TextSelectionInfo info = TextTargetReader.Inspect(database, ids, UserSettings.Load());
            if (info.Count == 0)
            {
                editor.WriteMessage("\nText Framer: the selection contains no usable text objects.");
                return;
            }

            using (FrameOptionsForm form = new FrameOptionsForm(info.Style, info.SampleText, info.Count, info.TextHeight))
            {
                System.Windows.Forms.DialogResult result = Application.ShowModalDialog(form);
                if (result != System.Windows.Forms.DialogResult.OK)
                {
                    return;
                }

                FrameStyle style = form.SelectedStyle;
                UserSettings.Save(style);

                int framed = ApplyFrames(database, ids, style, editor);
                if (framed > 0)
                {
                    editor.WriteMessage(string.Format(
                        "\nText Framer: {0} frame(s) applied. Frames auto-fit when the text changes.",
                        framed));
                }
                else
                {
                    editor.WriteMessage("\nText Framer: no frames were created. Empty or zero-size text was skipped.");
                }
            }
        }

        [CommandMethod("TEXTFRAMEREMOVE")]
        public static void RemoveFrames()
        {
            Document document = Application.DocumentManager.MdiActiveDocument;
            if (document == null)
            {
                return;
            }

            Database database = document.Database;
            Editor editor = document.Editor;

            ObjectId[] ids = TextTargetReader.SelectText(document);
            if (ids.Length == 0)
            {
                editor.WriteMessage("\nText Framer: no TEXT or MTEXT objects were selected.");
                return;
            }

            int removed = 0;
            FrameService.SuppressAutoUpdate();
            try
            {
                for (int i = 0; i < ids.Length; i++)
                {
                    try
                    {
                        using (Transaction transaction = database.TransactionManager.StartTransaction())
                        {
                            DBObject obj = transaction.GetObject(ids[i], OpenMode.ForRead, false);
                            Entity entity = obj as Entity;
                            if (entity == null)
                            {
                                transaction.Abort();
                                continue;
                            }

                            if (!entity.IsWriteEnabled)
                            {
                                entity.UpgradeOpen();
                            }

                            if (FrameService.RemoveFrame(transaction, database, entity))
                            {
                                transaction.Commit();
                                removed++;
                            }
                            else
                            {
                                transaction.Abort();
                            }
                        }
                    }
                    catch
                    {
                        // Continue with the rest of the selection.
                    }
                }
            }
            finally
            {
                FrameService.ResumeAutoUpdate();
            }

            editor.WriteMessage(string.Format("\nText Framer: removed {0} frame(s).", removed));
        }

        private static int ApplyFrames(Database database, ObjectId[] ids, FrameStyle style, Editor editor)
        {
            int framed = 0;
            int skipped = 0;
            Dictionary<ObjectId, ObjectIdCollection> framesByOwner = new Dictionary<ObjectId, ObjectIdCollection>();

            FrameService.SuppressAutoUpdate();
            try
            {
                for (int i = 0; i < ids.Length; i++)
                {
                    try
                    {
                        using (Transaction transaction = database.TransactionManager.StartTransaction())
                        {
                            DBObject obj = transaction.GetObject(ids[i], OpenMode.ForRead, false);
                            Entity entity = obj as Entity;
                            if (entity == null)
                            {
                                skipped++;
                                transaction.Abort();
                                continue;
                            }

                            if (!entity.IsWriteEnabled)
                            {
                                entity.UpgradeOpen();
                            }

                            ObjectId frameId;
                            ObjectId ownerId;
                            if (!FrameService.ApplyFrame(transaction, database, entity, style, out frameId, out ownerId))
                            {
                                skipped++;
                                transaction.Abort();
                                continue;
                            }

                            transaction.Commit();
                            framed++;

                            ObjectIdCollection frames;
                            if (!framesByOwner.TryGetValue(ownerId, out frames))
                            {
                                frames = new ObjectIdCollection();
                                framesByOwner[ownerId] = frames;
                            }

                            frames.Add(frameId);
                        }
                    }
                    catch
                    {
                        skipped++;
                    }
                }

                foreach (KeyValuePair<ObjectId, ObjectIdCollection> pair in framesByOwner)
                {
                    try
                    {
                        using (Transaction transaction = database.TransactionManager.StartTransaction())
                        {
                            BlockTableRecord owner = (BlockTableRecord)transaction.GetObject(pair.Key, OpenMode.ForRead, false);
                            DrawOrderTable drawOrder = (DrawOrderTable)transaction.GetObject(owner.DrawOrderTableId, OpenMode.ForWrite, false);
                            drawOrder.MoveToBottom(pair.Value);
                            transaction.Commit();
                        }
                    }
                    catch
                    {
                        // Draw order is cosmetic; never fail the frame command for it.
                    }
                }
            }
            finally
            {
                FrameService.ResumeAutoUpdate();
            }

            if (skipped > 0)
            {
                editor.WriteMessage(string.Format(
                    "\nText Framer: skipped {0} empty or unsupported text object(s).",
                    skipped));
            }

            return framed;
        }
    }
}
