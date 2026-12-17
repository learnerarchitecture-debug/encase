using System;
#if ZWCAD
using ZwSoft.ZwCAD.DatabaseServices;
#else
using Autodesk.AutoCAD.DatabaseServices;
#endif
using TextFramer.Core;

namespace TextFramer.Host
{
    /// <summary>
    /// Watches one drawing database. Every text object that carries a
    /// TEXTFRAMER link is refreshed as soon as its properties change.
    /// </summary>
    internal sealed class FrameReactor : IDisposable
    {
        private readonly Database _database;
        private bool _disposed;

        public FrameReactor(Database database)
        {
            _database = database;
            _database.ObjectModified += OnObjectModified;
            _database.ObjectErased += OnObjectErased;
        }

        public void Dispose()
        {
            if (_disposed)
            {
                return;
            }

            _disposed = true;
            try
            {
                _database.ObjectModified -= OnObjectModified;
                _database.ObjectErased -= OnObjectErased;
            }
            catch
            {
                // The database is already shutting down.
            }
        }

        private void OnObjectModified(object sender, ObjectEventArgs e)
        {
            if (FrameService.IsSuppressed || e == null)
            {
                return;
            }

            DBObject obj = e.DBObject;
            if (obj == null || obj.IsErased)
            {
                return;
            }

            if (!(obj is DBText) && !(obj is MText))
            {
                return;
            }

            string data = FrameService.ReadTextLink(obj);
            TextFrameLink link;
            if (!FrameLinkCodec.TryParseTextLink(data, out link))
            {
                return;
            }

            try
            {
                FrameService.RefreshFrame(_database, (Entity)obj, link);
            }
            catch
            {
                // Auto-fit must never break the host command that changed the text.
            }
        }

        private void OnObjectErased(object sender, ObjectErasedEventArgs e)
        {
            if (FrameService.IsSuppressed || e == null || !e.Erased)
            {
                return;
            }

            DBObject obj = e.DBObject;
            if (obj == null || (!(obj is DBText) && !(obj is MText)))
            {
                return;
            }

            string data = FrameService.ReadTextLink(obj);
            TextFrameLink link;
            if (!FrameLinkCodec.TryParseTextLink(data, out link))
            {
                return;
            }

            try
            {
                FrameService.EraseLinkedFrame(_database, link, obj.Handle.ToString());
            }
            catch
            {
                // The text and frame may both be leaving the drawing.
            }
        }
    }
}
