using System;
using System.IO;
using System.Management.Automation;
using System.Management.Automation.Runspaces;
using System.Reflection;
using System.Threading;
using System.Windows.Forms;

internal static class Launcher
{
    [STAThread]
    private static int Main(string[] args)
    {
        bool smokeTest = Array.IndexOf(args, "--smoke-test") >= 0;
        try
        {
            using (Runspace runspace = RunspaceFactory.CreateRunspace())
            {
                runspace.ApartmentState = ApartmentState.STA;
                runspace.ThreadOptions = PSThreadOptions.UseCurrentThread;
                runspace.Open();

                using (PowerShell engine = PowerShell.Create())
                {
                    engine.Runspace = runspace;
                    engine.AddScript(ReadResource("SYSClean.ps1"));
                    engine.AddParameter("EmbeddedCore", ReadResource("SYSClean.Core.psm1"));
                    var version = (AssemblyInformationalVersionAttribute)Attribute.GetCustomAttribute(
                        Assembly.GetExecutingAssembly(), typeof(AssemblyInformationalVersionAttribute));
                    engine.AddParameter("AppVersion", version.InformationalVersion);
                    engine.AddParameter("SmokeTest", smokeTest);
                    engine.Invoke();
                    if (engine.HadErrors)
                        throw new InvalidOperationException(engine.Streams.Error[0].ToString());
                }
            }
            return 0;
        }
        catch (Exception error)
        {
            if (smokeTest)
                Console.Error.WriteLine(error);
            else
                MessageBox.Show(error.Message, "SYSClean", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }

    private static string ReadResource(string name)
    {
        using (Stream stream = Assembly.GetExecutingAssembly().GetManifestResourceStream(name))
        using (StreamReader reader = new StreamReader(stream))
            return reader.ReadToEnd();
    }
}
