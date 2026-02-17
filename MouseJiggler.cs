using System;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;
using System.Drawing;

class MouseJiggler
{
    [DllImport("kernel32.dll")]
    static extern uint SetThreadExecutionState(uint esFlags);

    const uint ES_CONTINUOUS = 0x80000000;
    const uint ES_SYSTEM_REQUIRED = 0x00000001;
    const uint ES_DISPLAY_REQUIRED = 0x00000002;

    static NotifyIcon trayIcon;
    static bool running = true;
    static Thread jigglerThread;

    [STAThread]
    static void Main()
    {
        Application.EnableVisualStyles();

        trayIcon = new NotifyIcon
        {
            Icon = SystemIcons.Application,
            Text = "Mouse Jiggler - Running",
            Visible = true
        };

        var menu = new ContextMenuStrip();
        menu.Items.Add("Exit", null, (s, e) =>
        {
            running = false;
            SetThreadExecutionState(ES_CONTINUOUS);
            trayIcon.Visible = false;
            Application.Exit();
        });
        trayIcon.ContextMenuStrip = menu;

        trayIcon.ShowBalloonTip(2000, "Mouse Jiggler", "Running in system tray. Right-click to exit.", ToolTipIcon.Info);

        jigglerThread = new Thread(() =>
        {
            while (running)
            {
                SetThreadExecutionState(ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED);

                var pos = Cursor.Position;
                Cursor.Position = new Point(pos.X + 1, pos.Y);
                Thread.Sleep(50);
                Cursor.Position = pos;

                Thread.Sleep(60000);
            }
        });
        jigglerThread.IsBackground = true;
        jigglerThread.Start();

        Application.Run();
    }
}
