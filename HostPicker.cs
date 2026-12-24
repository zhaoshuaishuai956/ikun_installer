namespace ikun_installer;

internal sealed class HostPicker : Form
{
    internal int SelectedHost { get; private set; }

    internal HostPicker()
    {
        Text = $"爱坤工具箱  v{Versioning.GetLocalVersion()}";
        Font = new Font("Microsoft YaHei UI", 10);
        AutoScaleMode = AutoScaleMode.Dpi;
        StartPosition = FormStartPosition.CenterScreen;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = MinimizeBox = false;
        ClientSize = new Size(500, 246);
        BackColor = Color.White;
        Controls.Add(new Label { Text = "选择要安装或更新的版本", AutoSize = true,
            Location = new Point(24, 20), Font = new Font(Font.FontFamily, 15, FontStyle.Bold) });
        Controls.Add(new Label { Text = "两个版本可以共存。每次只更新所选版本。", AutoSize = true,
            Location = new Point(26, 62), ForeColor = Color.DimGray });
        int x = 26;
        foreach (int major in new[] { 2612, 1847 })
        {
            HostTarget.Select(major);
            bool found = HostTarget.Candidates().Any(HostTarget.Matches);
            var button = new Button {
                Text = HostTarget.Label, Size = new Size(214, 66), Location = new Point(x, 106),
                Font = new Font(Font.FontFamily, 14, FontStyle.Bold),
                BackColor = Color.FromArgb(32, 90, 172), ForeColor = Color.White,
                FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand };
            button.Click += (_, _) => { SelectedHost = major; DialogResult = DialogResult.OK; };
            Controls.Add(button);
            Controls.Add(new Label { Text = found ? "已检测到安装目录" : "可手动选择安装目录",
                TextAlign = ContentAlignment.MiddleCenter, ForeColor = found ? Color.SeaGreen : Color.DimGray,
                Location = new Point(x, 182), Size = new Size(214, 28) });
            x += 234;
        }
    }
}
