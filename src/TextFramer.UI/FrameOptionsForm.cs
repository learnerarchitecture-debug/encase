using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;
using TextFramer.Core;
using TextFramer.UI.Controls;
using FrameStyle = TextFramer.Core.FrameStyle;

namespace TextFramer.UI
{
    /// <summary>
    /// The complete, code-only WinForms interface. It has no designer dependency,
    /// which keeps deployment to AutoCAD and ZWCAD to three DLLs.
    /// </summary>
    public sealed class FrameOptionsForm : Form
    {
        private readonly FrameStyle _style;
        private readonly string _sampleText;
        private readonly int _selectionCount;
        private readonly double _textHeight;
        private bool _updating;

        private FramePreviewControl _preview;
        private FlowLayoutPanel _settingsFlow;
        private ShapeTile[] _shapeTiles;
        private TrackBar _paddingTrack;
        private NumericUpDown _paddingNumber;
        private TrackBar _amountTrack;
        private NumericUpDown _amountNumber;
        private Label _amountHeading;
        private ComboBox _colorCombo;
        private ComboBox _lineWeightCombo;
        private CheckBox _matchRotation;
        private CheckBox _useTextLayer;
        private TextBox _layerText;
        private Label _footerStatus;
        private RoundedButton _applyButton;
        private RoundedButton _cancelButton;

        public FrameOptionsForm(FrameStyle style, string sampleText, int selectionCount, double textHeight)
        {
            _style = (style ?? FrameStyle.CreateDefault()).Clone();
            _style.Normalize();
            _sampleText = sampleText;
            _selectionCount = selectionCount;
            _textHeight = textHeight;

            InitializeComponent();
            ApplyStyleToControls();
            UpdatePreview();
        }

        public FrameStyle SelectedStyle
        {
            get
            {
                if (_layerText != null)
                {
                    _style.FrameLayer = _layerText.Text;
                }

                _style.Normalize();
                return _style.Clone();
            }
        }

        private void InitializeComponent()
        {
            SuspendLayout();

            Text = "Text Framer";
            StartPosition = FormStartPosition.CenterScreen;
            ClientSize = new Size(1000, 720);
            MinimumSize = new Size(900, 640);
            BackColor = Theme.Background;
            ForeColor = Theme.Text;
            Font = Theme.Font(9.0f);
            AutoScaleMode = AutoScaleMode.Dpi;
            DoubleBuffered = true;
            FormBorderStyle = FormBorderStyle.Sizable;
            MaximizeBox = false;
            ShowInTaskbar = false;
            KeyPreview = true;

            try
            {
                Icon = SystemIcons.Application;
            }
            catch
            {
                // The system icon is optional.
            }

            TableLayoutPanel root = new TableLayoutPanel();
            root.Dock = DockStyle.Fill;
            root.ColumnCount = 1;
            root.RowCount = 3;
            root.BackColor = Theme.Background;
            root.RowStyles.Add(new RowStyle(SizeType.Absolute, 88.0f));
            root.RowStyles.Add(new RowStyle(SizeType.Percent, 100.0f));
            root.RowStyles.Add(new RowStyle(SizeType.Absolute, 78.0f));
            Controls.Add(root);

            HeaderPanel header = new HeaderPanel();
            header.Dock = DockStyle.Fill;
            header.Title = "Text Framer";
            header.Subtitle = BuildHeaderSubtitle();
            header.BadgeText = "AUTO-FIT ON";
            root.Controls.Add(header, 0, 0);

            TableLayoutPanel content = new TableLayoutPanel();
            content.Dock = DockStyle.Fill;
            content.BackColor = Theme.Background;
            content.Padding = new Padding(18, 16, 18, 10);
            content.ColumnCount = 2;
            content.RowCount = 1;
            content.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 60.0f));
            content.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 40.0f));
            root.Controls.Add(content, 0, 1);

            _preview = new FramePreviewControl();
            _preview.Dock = DockStyle.Fill;
            _preview.Margin = new Padding(0, 0, 12, 0);
            content.Controls.Add(_preview, 0, 0);

            CardPanel settingsCard = new CardPanel();
            settingsCard.Dock = DockStyle.Fill;
            settingsCard.Margin = new Padding(12, 0, 0, 0);
            settingsCard.Padding = new Padding(16);
            settingsCard.CornerRadius = 14;
            content.Controls.Add(settingsCard, 1, 0);

            _settingsFlow = new FlowLayoutPanel();
            _settingsFlow.Dock = DockStyle.Fill;
            _settingsFlow.BackColor = Theme.Surface;
            _settingsFlow.FlowDirection = FlowDirection.TopDown;
            _settingsFlow.WrapContents = false;
            _settingsFlow.AutoScroll = true;
            _settingsFlow.Padding = new Padding(0, 0, 4, 8);
            _settingsFlow.Resize += SettingsFlowResize;
            settingsCard.Controls.Add(_settingsFlow);

            BuildShapeSection();
            BuildPaddingSection();
            BuildAmountSection();
            BuildStyleSection();
            BuildPlacementSection();
            BuildInfoPanel();

            Panel footer = new Panel();
            footer.Dock = DockStyle.Fill;
            footer.BackColor = Theme.Surface;
            footer.Paint += FooterPaint;
            root.Controls.Add(footer, 0, 2);

            _footerStatus = new Label();
            _footerStatus.AutoSize = false;
            _footerStatus.Left = 24;
            _footerStatus.Top = 16;
            _footerStatus.Width = 500;
            _footerStatus.Height = 20;
            _footerStatus.Font = Theme.Font(9.5f, FontStyle.Bold);
            _footerStatus.ForeColor = Theme.Text;
            _footerStatus.Text = BuildFooterStatus();
            footer.Controls.Add(_footerStatus);

            Label footerHint = new Label();
            footerHint.AutoSize = false;
            footerHint.Left = 24;
            footerHint.Top = 38;
            footerHint.Width = 520;
            footerHint.Height = 20;
            footerHint.Font = Theme.Font(8.1f);
            footerHint.ForeColor = Theme.Muted;
            footerHint.Text = "Apply writes the frame to the drawing. Later text edits and scales update it automatically.";
            footer.Controls.Add(footerHint);

            _cancelButton = new RoundedButton();
            _cancelButton.Text = "Cancel";
            _cancelButton.Width = 108;
            _cancelButton.Height = 42;
            _cancelButton.FillColor = Theme.Surface;
            _cancelButton.HoverColor = Color.FromArgb(244, 247, 252);
            _cancelButton.PressedColor = Color.FromArgb(232, 238, 247);
            _cancelButton.BorderColor = Theme.Border;
            _cancelButton.BorderWidth = 1;
            _cancelButton.TextColor = Theme.Text;
            _cancelButton.Font = Theme.Font(9.0f, FontStyle.Bold);
            _cancelButton.DialogResult = DialogResult.Cancel;
            footer.Controls.Add(_cancelButton);

            _applyButton = new RoundedButton();
            _applyButton.Text = "Apply Frame";
            _applyButton.Width = 146;
            _applyButton.Height = 42;
            _applyButton.Font = Theme.Font(9.0f, FontStyle.Bold);
            _applyButton.DialogResult = DialogResult.OK;
            footer.Controls.Add(_applyButton);

            footer.Resize += delegate
            {
                int right = footer.ClientSize.Width - 24;
                _applyButton.Left = right - _applyButton.Width;
                _applyButton.Top = 18;
                _cancelButton.Left = _applyButton.Left - _cancelButton.Width - 10;
                _cancelButton.Top = 18;
                _footerStatus.Width = Math.Max(220, _cancelButton.Left - 44);
                footerHint.Width = Math.Max(220, _cancelButton.Left - 44);
            };

            AcceptButton = _applyButton;
            CancelButton = _cancelButton;

            ResumeLayout(true);
        }

        private void BuildShapeSection()
        {
            AddSectionHeading("FRAME SHAPE");
            AddDescription("Choose the outline. Every shape is generated from the measured text extents.");

            TableLayoutPanel grid = new TableLayoutPanel();
            grid.BackColor = Theme.Surface;
            grid.ColumnCount = 4;
            grid.RowCount = 2;
            grid.Height = 150;
            grid.Margin = new Padding(0, 0, 0, 4);
            grid.AutoSize = false;
            for (int c = 0; c < 4; c++)
            {
                grid.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 25.0f));
            }

            for (int r = 0; r < 2; r++)
            {
                grid.RowStyles.Add(new RowStyle(SizeType.Percent, 50.0f));
            }

            _shapeTiles = new ShapeTile[ShapeCatalog.All.Count];
            for (int i = 0; i < ShapeCatalog.All.Count; i++)
            {
                ShapeInfo info = ShapeCatalog.All[i];
                ShapeTile tile = new ShapeTile(info.Shape, info.Name);
                tile.Dock = DockStyle.Fill;
                tile.Margin = new Padding(3);
                tile.Amount = _style.ShapeAmount;
                tile.Selected = info.Shape == _style.Shape;
                tile.ShapeSelected += ShapeTileSelected;
                _shapeTiles[i] = tile;
                grid.Controls.Add(tile, i % 4, i / 4);
            }

            AddFlowControl(grid, 150);
        }

        private void BuildPaddingSection()
        {
            AddSectionHeading("PADDING");
            AddDescription("Padding is a multiple of text height, so a 2 mm label and a 20 mm label keep the same visual spacing.");

            _paddingTrack = new TrackBar();
            _paddingTrack.Minimum = 0;
            _paddingTrack.Maximum = 300;
            _paddingTrack.TickStyle = TickStyle.None;
            _paddingTrack.SmallChange = 1;
            _paddingTrack.LargeChange = 10;
            _paddingTrack.Dock = DockStyle.Fill;
            _paddingTrack.BackColor = Theme.Surface;
            _paddingTrack.Scroll += PaddingTrackScroll;

            _paddingNumber = new NumericUpDown();
            _paddingNumber.DecimalPlaces = 2;
            _paddingNumber.Increment = 0.05M;
            _paddingNumber.Minimum = 0.0M;
            _paddingNumber.Maximum = 3.0M;
            _paddingNumber.Dock = DockStyle.Fill;
            _paddingNumber.TextAlign = HorizontalAlignment.Right;
            _paddingNumber.BorderStyle = BorderStyle.FixedSingle;
            _paddingNumber.ValueChanged += PaddingNumberChanged;

            Label suffix = new Label();
            suffix.Text = "x text height";
            suffix.Dock = DockStyle.Fill;
            suffix.TextAlign = ContentAlignment.MiddleLeft;
            suffix.Font = Theme.Font(8.1f);
            suffix.ForeColor = Theme.Muted;

            TableLayoutPanel row = CreateSliderRow(_paddingTrack, _paddingNumber, suffix);
            AddFlowControl(row, 36);
        }

        private void BuildAmountSection()
        {
            _amountHeading = AddSectionHeading("SHAPE DETAIL");

            _amountTrack = new TrackBar();
            _amountTrack.Minimum = 0;
            _amountTrack.Maximum = 100;
            _amountTrack.TickStyle = TickStyle.None;
            _amountTrack.SmallChange = 1;
            _amountTrack.LargeChange = 5;
            _amountTrack.Dock = DockStyle.Fill;
            _amountTrack.BackColor = Theme.Surface;
            _amountTrack.Scroll += AmountTrackScroll;

            _amountNumber = new NumericUpDown();
            _amountNumber.DecimalPlaces = 0;
            _amountNumber.Increment = 5.0M;
            _amountNumber.Minimum = 0.0M;
            _amountNumber.Maximum = 100.0M;
            _amountNumber.Dock = DockStyle.Fill;
            _amountNumber.TextAlign = HorizontalAlignment.Right;
            _amountNumber.BorderStyle = BorderStyle.FixedSingle;
            _amountNumber.ValueChanged += AmountNumberChanged;

            Label suffix = new Label();
            suffix.Text = "%";
            suffix.Dock = DockStyle.Fill;
            suffix.TextAlign = ContentAlignment.MiddleLeft;
            suffix.Font = Theme.Font(8.1f);
            suffix.ForeColor = Theme.Muted;

            TableLayoutPanel row = CreateSliderRow(_amountTrack, _amountNumber, suffix);
            AddFlowControl(row, 36);
        }

        private void BuildStyleSection()
        {
            AddSectionHeading("FRAME STYLE");

            _colorCombo = new ComboBox();
            _colorCombo.DropDownStyle = ComboBoxStyle.DropDownList;
            _colorCombo.FlatStyle = FlatStyle.Flat;
            _colorCombo.DrawMode = DrawMode.OwnerDrawFixed;
            _colorCombo.ItemHeight = 22;
            _colorCombo.IntegralHeight = false;
            _colorCombo.MaxDropDownItems = 10;
            _colorCombo.DrawItem += ColorComboDrawItem;
            for (int i = 0; i < CadPalette.Colors.Count; i++)
            {
                _colorCombo.Items.Add(CadPalette.Colors[i]);
            }
            _colorCombo.SelectedIndexChanged += ColorChanged;

            _lineWeightCombo = new ComboBox();
            _lineWeightCombo.DropDownStyle = ComboBoxStyle.DropDownList;
            _lineWeightCombo.FlatStyle = FlatStyle.Flat;
            _lineWeightCombo.IntegralHeight = false;
            _lineWeightCombo.MaxDropDownItems = 12;
            for (int i = 0; i < CadPalette.LineWeights.Count; i++)
            {
                _lineWeightCombo.Items.Add(CadPalette.LineWeights[i]);
            }
            _lineWeightCombo.SelectedIndexChanged += LineWeightChanged;

            TableLayoutPanel row = new TableLayoutPanel();
            row.BackColor = Theme.Surface;
            row.ColumnCount = 2;
            row.RowCount = 1;
            row.Height = 56;
            row.Margin = new Padding(0, 0, 0, 6);
            row.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 50.0f));
            row.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 50.0f));
            row.Controls.Add(CreateComboCell("Color", _colorCombo), 0, 0);
            row.Controls.Add(CreateComboCell("Line weight", _lineWeightCombo), 1, 0);
            AddFlowControl(row, 56);
        }

        private void BuildPlacementSection()
        {
            AddSectionHeading("PLACEMENT");

            _matchRotation = new CheckBox();
            _matchRotation.Text = "Match text rotation";
            _matchRotation.AutoSize = false;
            _matchRotation.Height = 24;
            _matchRotation.Font = Theme.Font(9.0f);
            _matchRotation.ForeColor = Theme.Text;
            _matchRotation.CheckedChanged += MatchRotationChanged;
            AddFlowControl(_matchRotation, 24);

            _useTextLayer = new CheckBox();
            _useTextLayer.Text = "Use the text object's layer";
            _useTextLayer.AutoSize = false;
            _useTextLayer.Height = 24;
            _useTextLayer.Font = Theme.Font(9.0f);
            _useTextLayer.ForeColor = Theme.Text;
            _useTextLayer.CheckedChanged += UseTextLayerChanged;
            AddFlowControl(_useTextLayer, 24);

            Panel layerPanel = new Panel();
            layerPanel.BackColor = Theme.Surface;
            layerPanel.Height = 52;
            layerPanel.Margin = new Padding(0, 2, 0, 6);

            Label layerLabel = new Label();
            layerLabel.Text = "Frame layer";
            layerLabel.Left = 0;
            layerLabel.Top = 0;
            layerLabel.Width = 300;
            layerLabel.Height = 18;
            layerLabel.Font = Theme.Font(8.1f);
            layerLabel.ForeColor = Theme.Muted;
            layerPanel.Controls.Add(layerLabel);

            _layerText = new TextBox();
            _layerText.Left = 0;
            _layerText.Top = 20;
            _layerText.Width = 300;
            _layerText.Height = 26;
            _layerText.BorderStyle = BorderStyle.FixedSingle;
            _layerText.Font = Theme.Font(9.0f);
            _layerText.MaxLength = FrameStyle.MaxLayerNameLength;
            _layerText.TextChanged += LayerTextChanged;
            layerPanel.Controls.Add(_layerText);

            layerPanel.Resize += delegate
            {
                layerLabel.Width = layerPanel.ClientSize.Width;
                _layerText.Width = layerPanel.ClientSize.Width;
            };

            AddFlowControl(layerPanel, 52);
        }

        private void BuildInfoPanel()
        {
            Panel info = new Panel();
            info.BackColor = Theme.InfoSoft;
            info.Height = 62;
            info.Margin = new Padding(0, 6, 0, 0);
            info.Padding = new Padding(10);

            Label text = new Label();
            text.Text = "Auto-fit is active. Frames are linked to their text: edit, move, or scale the text and the frame follows. Re-run TEXTFRAME to restyle it.";
            text.Dock = DockStyle.Fill;
            text.Font = Theme.Font(8.2f);
            text.ForeColor = Theme.InfoText;
            text.AutoSize = false;
            info.Controls.Add(text);

            AddFlowControl(info, 62);
        }

        private Label AddSectionHeading(string text)
        {
            Label label = new Label();
            label.Text = text;
            label.AutoSize = false;
            label.Height = 18;
            label.Margin = new Padding(0, 8, 0, 3);
            label.Font = Theme.Font(7.8f, FontStyle.Bold);
            label.ForeColor = Theme.Muted;
            _settingsFlow.Controls.Add(label);
            ResizeFlowChildren();
            return label;
        }

        private void AddDescription(string text)
        {
            Label label = new Label();
            label.Text = text;
            label.AutoSize = false;
            label.Height = 30;
            label.Margin = new Padding(0, 0, 0, 4);
            label.Font = Theme.Font(8.1f);
            label.ForeColor = Theme.Muted;
            _settingsFlow.Controls.Add(label);
            ResizeFlowChildren();
        }

        private void AddFlowControl(Control control, int height)
        {
            control.AutoSize = false;
            control.Height = height;
            control.Margin = new Padding(0, 0, 0, 5);
            _settingsFlow.Controls.Add(control);
            ResizeFlowChildren();
        }

        private TableLayoutPanel CreateSliderRow(TrackBar track, NumericUpDown number, Label suffix)
        {
            TableLayoutPanel row = new TableLayoutPanel();
            row.BackColor = Theme.Surface;
            row.ColumnCount = 3;
            row.RowCount = 1;
            row.Height = 34;
            row.Margin = new Padding(0, 0, 0, 6);
            row.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100.0f));
            row.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 70.0f));
            row.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 78.0f));
            row.Controls.Add(track, 0, 0);
            row.Controls.Add(number, 1, 0);
            row.Controls.Add(suffix, 2, 0);
            return row;
        }

        private Panel CreateComboCell(string labelText, ComboBox combo)
        {
            Panel cell = new Panel();
            cell.Dock = DockStyle.Fill;
            cell.BackColor = Theme.Surface;
            cell.Margin = new Padding(0, 0, 6, 0);

            Label label = new Label();
            label.Text = labelText;
            label.Left = 0;
            label.Top = 0;
            label.Width = 140;
            label.Height = 16;
            label.Font = Theme.Font(8.0f);
            label.ForeColor = Theme.Muted;
            cell.Controls.Add(label);

            combo.Left = 0;
            combo.Top = 18;
            combo.Width = 140;
            combo.Height = 26;
            combo.Anchor = AnchorStyles.Left | AnchorStyles.Top | AnchorStyles.Right;
            cell.Controls.Add(combo);

            cell.Resize += delegate
            {
                label.Width = cell.ClientSize.Width;
                combo.Width = cell.ClientSize.Width;
            };

            return cell;
        }

        private void SettingsFlowResize(object sender, EventArgs e)
        {
            ResizeFlowChildren();
        }

        private void ResizeFlowChildren()
        {
            if (_settingsFlow == null)
            {
                return;
            }

            int available = _settingsFlow.ClientSize.Width - _settingsFlow.Padding.Horizontal - 4;
            if (_settingsFlow.VerticalScroll.Visible)
            {
                available -= 18;
            }

            available = Math.Max(180, available);
            for (int i = 0; i < _settingsFlow.Controls.Count; i++)
            {
                _settingsFlow.Controls[i].Width = available;
            }
        }

        private void ApplyStyleToControls()
        {
            _updating = true;
            try
            {
                for (int i = 0; i < _shapeTiles.Length; i++)
                {
                    _shapeTiles[i].Selected = _shapeTiles[i].Shape == _style.Shape;
                    _shapeTiles[i].Amount = _style.ShapeAmount;
                }

                _style.PaddingFactor = PolygonMathClamp(_style.PaddingFactor, 0.0, 3.0);
                _paddingTrack.Value = (int)Math.Round(_style.PaddingFactor * 100.0);
                _paddingNumber.Value = (decimal)_style.PaddingFactor;
                _amountTrack.Value = (int)Math.Round(PolygonMathClamp(_style.ShapeAmount, 0.0, 100.0));
                _amountNumber.Value = (decimal)PolygonMathClamp(_style.ShapeAmount, 0.0, 100.0);

                ColorOption colorOption = CadPalette.FindColor(_style.ColorIndex);
                _colorCombo.SelectedItem = colorOption;
                _style.ColorIndex = colorOption.Aci;

                LineWeightOption lineWeightOption = CadPalette.FindLineWeight(_style.LineWeightMm);
                _lineWeightCombo.SelectedItem = lineWeightOption;
                _style.LineWeightMm = lineWeightOption.Millimeters;

                _matchRotation.Checked = _style.MatchTextRotation;
                _useTextLayer.Checked = _style.UseTextLayer;
                _layerText.Text = _style.FrameLayer;

                UpdateAmountState();
                UpdateLayerState();
            }
            finally
            {
                _updating = false;
            }
        }

        private void UpdateAmountState()
        {
            ShapeInfo info = ShapeCatalog.Get(_style.Shape);
            bool enabled = info.UsesAmount;
            _amountTrack.Enabled = enabled;
            _amountNumber.Enabled = enabled;
            _amountHeading.Text = enabled
                ? "SHAPE DETAIL - " + info.AmountLabel.ToUpperInvariant()
                : "SHAPE DETAIL - NOT USED";
        }

        private void UpdateLayerState()
        {
            bool enabled = !_useTextLayer.Checked;
            _layerText.Enabled = enabled;
            _layerText.BackColor = enabled ? Theme.Surface : Color.FromArgb(244, 246, 250);
        }

        private void UpdatePreview()
        {
            if (_preview != null)
            {
                _preview.SetPreview(_style, _sampleText, _selectionCount, _textHeight);
            }
        }

        private void UpdateShapeTiles()
        {
            for (int i = 0; i < _shapeTiles.Length; i++)
            {
                _shapeTiles[i].Selected = _shapeTiles[i].Shape == _style.Shape;
                _shapeTiles[i].Amount = _style.ShapeAmount;
            }
        }

        private void ShapeTileSelected(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            ShapeTile tile = sender as ShapeTile;
            if (tile == null)
            {
                return;
            }

            _style.Shape = tile.Shape;
            UpdateShapeTiles();
            UpdateAmountState();
            UpdatePreview();
        }

        private void PaddingTrackScroll(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            _style.PaddingFactor = _paddingTrack.Value / 100.0;
            _updating = true;
            _paddingNumber.Value = (decimal)PolygonMathClamp(_style.PaddingFactor, 0.0, 3.0);
            _updating = false;
            UpdatePreview();
        }

        private void PaddingNumberChanged(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            _style.PaddingFactor = (double)_paddingNumber.Value;
            _updating = true;
            _paddingTrack.Value = (int)Math.Round(_style.PaddingFactor * 100.0);
            _updating = false;
            UpdatePreview();
        }

        private void AmountTrackScroll(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            _style.ShapeAmount = _amountTrack.Value;
            _updating = true;
            _amountNumber.Value = (decimal)_style.ShapeAmount;
            _updating = false;
            UpdateShapeTiles();
            UpdatePreview();
        }

        private void AmountNumberChanged(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            _style.ShapeAmount = (double)_amountNumber.Value;
            _updating = true;
            _amountTrack.Value = (int)Math.Round(_style.ShapeAmount);
            _updating = false;
            UpdateShapeTiles();
            UpdatePreview();
        }

        private void ColorChanged(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            ColorOption option = _colorCombo.SelectedItem as ColorOption;
            if (option != null)
            {
                _style.ColorIndex = option.Aci;
                UpdatePreview();
            }
        }

        private void LineWeightChanged(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            LineWeightOption option = _lineWeightCombo.SelectedItem as LineWeightOption;
            if (option != null)
            {
                _style.LineWeightMm = option.Millimeters;
                UpdatePreview();
            }
        }

        private void MatchRotationChanged(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            _style.MatchTextRotation = _matchRotation.Checked;
            UpdatePreview();
        }

        private void UseTextLayerChanged(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            _style.UseTextLayer = _useTextLayer.Checked;
            UpdateLayerState();
        }

        private void LayerTextChanged(object sender, EventArgs e)
        {
            if (_updating)
            {
                return;
            }

            _style.FrameLayer = _layerText.Text;
        }

        private void ColorComboDrawItem(object sender, DrawItemEventArgs e)
        {
            if (e.Index < 0)
            {
                return;
            }

            ColorOption option = _colorCombo.Items[e.Index] as ColorOption;
            if (option == null)
            {
                return;
            }

            e.DrawBackground();
            Rectangle swatch = new Rectangle(e.Bounds.Left + 5, e.Bounds.Top + 4, 14, 14);
            using (GraphicsPath path = Theme.RoundedRect(swatch, 4.0f))
            using (SolidBrush fill = new SolidBrush(option.PreviewColor))
            using (Pen border = new Pen(Color.FromArgb(80, 60, 72, 90), 1.0f))
            {
                e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
                e.Graphics.FillPath(fill, path);
                e.Graphics.DrawPath(border, path);
            }

            TextRenderer.DrawText(
                e.Graphics,
                option.Name,
                e.Font,
                new Rectangle(e.Bounds.Left + 27, e.Bounds.Top, e.Bounds.Width - 30, e.Bounds.Height),
                Theme.Text,
                TextFormatFlags.Left | TextFormatFlags.SingleLine | TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis);

            e.DrawFocusRectangle();
        }

        private void FooterPaint(object sender, PaintEventArgs e)
        {
            using (Pen pen = new Pen(Theme.Border, 1.0f))
            {
                e.Graphics.DrawLine(pen, 0, 0, ((Control)sender).Width, 0);
            }
        }

        private string BuildHeaderSubtitle()
        {
            string selection = _selectionCount <= 1
                ? "1 text object selected"
                : string.Format("{0} text objects selected", _selectionCount);
            return selection + "  |  Frames stay linked and auto-fit.";
        }

        private string BuildFooterStatus()
        {
            return _selectionCount <= 1
                ? "1 text object selected"
                : string.Format("{0} text objects selected", _selectionCount);
        }

        private static double PolygonMathClamp(double value, double min, double max)
        {
            if (value < min)
            {
                return min;
            }

            if (value > max)
            {
                return max;
            }

            return value;
        }
    }
}
