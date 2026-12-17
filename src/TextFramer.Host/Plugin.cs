using System;
using System.Collections.Generic;
#if ZWCAD
using ZwSoft.ZwCAD.ApplicationServices;
using ZwSoft.ZwCAD.DatabaseServices;
using ZwSoft.ZwCAD.Runtime;
#else
using Autodesk.AutoCAD.ApplicationServices;
using Autodesk.AutoCAD.DatabaseServices;
using Autodesk.AutoCAD.Runtime;
#endif

[assembly: ExtensionApplication(typeof(TextFramer.Host.Plugin))]

namespace TextFramer.Host
{
    /// <summary>
    /// Entry point used by both AutoCAD and ZWCAD. The same source is compiled
    /// twice, once against each host's managed API.
    /// </summary>
    public sealed class Plugin : IExtensionApplication
    {
        public void Initialize()
        {
            FrameReactorManager.Initialize();
        }

        public void Terminate()
        {
            FrameReactorManager.Terminate();
        }
    }

    internal static class FrameReactorManager
    {
        private static readonly Dictionary<Database, FrameReactor> Reactors =
            new Dictionary<Database, FrameReactor>();

        private static bool _initialized;

        public static void Initialize()
        {
            if (_initialized)
            {
                return;
            }

            _initialized = true;

            DocumentCollection documents = Application.DocumentManager;
            documents.DocumentCreated += OnDocumentCreated;
            documents.DocumentActivated += OnDocumentActivated;
            documents.DocumentToBeDestroyed += OnDocumentToBeDestroyed;

            AttachCurrentDocument();
        }

        public static void Terminate()
        {
            if (!_initialized)
            {
                return;
            }

            _initialized = false;

            try
            {
                DocumentCollection documents = Application.DocumentManager;
                documents.DocumentCreated -= OnDocumentCreated;
                documents.DocumentActivated -= OnDocumentActivated;
                documents.DocumentToBeDestroyed -= OnDocumentToBeDestroyed;
            }
            catch
            {
                // The host may already be shutting down.
            }

            lock (Reactors)
            {
                foreach (FrameReactor reactor in Reactors.Values)
                {
                    reactor.Dispose();
                }

                Reactors.Clear();
            }
        }

        private static void AttachCurrentDocument()
        {
            try
            {
                Document document = Application.DocumentManager.MdiActiveDocument;
                if (document != null)
                {
                    Attach(document.Database);
                }
            }
            catch
            {
                // No drawing is open yet.
            }
        }

        private static void Attach(Database database)
        {
            if (database == null)
            {
                return;
            }

            lock (Reactors)
            {
                if (Reactors.ContainsKey(database))
                {
                    return;
                }

                Reactors[database] = new FrameReactor(database);
            }
        }

        private static void Detach(Document document)
        {
            if (document == null)
            {
                return;
            }

            try
            {
                Database database = document.Database;
                lock (Reactors)
                {
                    FrameReactor reactor;
                    if (Reactors.TryGetValue(database, out reactor))
                    {
                        reactor.Dispose();
                        Reactors.Remove(database);
                    }
                }
            }
            catch
            {
                // The document database may already be unavailable.
            }
        }

        private static void OnDocumentCreated(object sender, DocumentCollectionEventArgs e)
        {
            if (e != null && e.Document != null)
            {
                Attach(e.Document.Database);
            }
        }

        private static void OnDocumentActivated(object sender, DocumentCollectionEventArgs e)
        {
            if (e != null && e.Document != null)
            {
                Attach(e.Document.Database);
            }
        }

        private static void OnDocumentToBeDestroyed(object sender, DocumentCollectionEventArgs e)
        {
            if (e != null)
            {
                Detach(e.Document);
            }
        }
    }
}
