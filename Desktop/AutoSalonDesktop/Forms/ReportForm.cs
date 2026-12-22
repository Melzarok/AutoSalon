using System;
using System.Data;
using System.Drawing;
using System.Windows.Forms;
using System.Windows.Forms.DataVisualization.Charting;
using AutoSalonDesktop.Data;

namespace AutoSalonDesktop.Forms
{
    // Вікно звітів: вибір звіту і періоду -> таблиця + діаграма
    public class ReportForm : Form
    {
        private readonly ReportRepository reportRepository;

        private ComboBox cmbReport;
        private DateTimePicker dtpFrom, dtpTo;
        private ListView listReport;
        private Chart chart;
        private Label lblTotal;

        public ReportForm(ReportRepository reportRepository)
        {
            this.reportRepository = reportRepository;
            BuildInterface();
        }

        private void BuildInterface()
        {
            Text = "AutoSalon — звіти";
            Font = new Font("Segoe UI", 10);
            StartPosition = FormStartPosition.CenterParent;
            Size = new Size(950, 680);
            MinimumSize = new Size(800, 500);

            Panel top = new Panel { Dock = DockStyle.Top, Height = 46 };
            Label lblReport = new Label { Text = "Звіт:", Location = new Point(8, 13), AutoSize = true };
            cmbReport = new ComboBox { Location = new Point(52, 10), Width = 270, DropDownStyle = ComboBoxStyle.DropDownList };
            cmbReport.Items.AddRange(new object[]
            {
                "Продажі за марками",
                "Продажі за менеджерами",
                "Продажі за місяцями",
                "Авто в наявності за марками"
            });
            cmbReport.SelectedIndex = 0;
            cmbReport.SelectedIndexChanged += CmbReport_SelectedIndexChanged;

            Label lblFrom = new Label { Text = "з:", Location = new Point(336, 13), AutoSize = true };
            dtpFrom = new DateTimePicker
            {
                Location = new Point(360, 10),
                Width = 120,
                Format = DateTimePickerFormat.Short,
                Value = new DateTime(DateTime.Today.Year, 1, 1)   // з початку року
            };
            Label lblTo = new Label { Text = "по:", Location = new Point(490, 13), AutoSize = true };
            dtpTo = new DateTimePicker
            {
                Location = new Point(522, 10),
                Width = 120,
                Format = DateTimePickerFormat.Short,
                Value = DateTime.Today
            };

            Button btnBuild = new Button { Text = "Сформувати", Location = new Point(656, 8), Size = new Size(120, 30) };
            btnBuild.Click += BtnBuild_Click;
            AcceptButton = btnBuild;

            top.Controls.AddRange(new Control[] { lblReport, cmbReport, lblFrom, dtpFrom, lblTo, dtpTo, btnBuild });

            listReport = new ListView
            {
                Dock = DockStyle.Fill,
                View = View.Details,
                FullRowSelect = true,
                GridLines = true
            };

            chart = new Chart { Dock = DockStyle.Bottom, Height = 300 };
            chart.ChartAreas.Add(new ChartArea("main"));
            chart.Legends.Add(new Legend("legend"));

            lblTotal = new Label
            {
                Dock = DockStyle.Bottom,
                Height = 28,
                TextAlign = ContentAlignment.MiddleRight,
                Font = new Font("Segoe UI", 10, FontStyle.Bold)
            };

            // Порядок додавання важливий для Dock: Fill — першим
            Controls.Add(listReport);
            Controls.Add(chart);
            Controls.Add(lblTotal);
            Controls.Add(top);
        }

        // Для звіту про склад період не потрібен — вимикаємо дати
        private void CmbReport_SelectedIndexChanged(object sender, EventArgs e)
        {
            bool needsPeriod = cmbReport.SelectedIndex != 3;
            dtpFrom.Enabled = needsPeriod;
            dtpTo.Enabled = needsPeriod;
        }

        private void BtnBuild_Click(object sender, EventArgs e)
        {
            if (dtpFrom.Value.Date > dtpTo.Value.Date)
            {
                MessageBox.Show("Дата «з» не може бути пізніше дати «по».", "AutoSalon");
                return;
            }

            DataTable table;
            string valueColumn;          // який стовпець показувати на діаграмі
            SeriesChartType chartType;   // вид діаграми

            try
            {
                switch (cmbReport.SelectedIndex)
                {
                    case 0:
                        table = reportRepository.SalesByBrand(dtpFrom.Value, dtpTo.Value);
                        valueColumn = "Сума";
                        chartType = SeriesChartType.Pie;
                        break;
                    case 1:
                        table = reportRepository.SalesByManager(dtpFrom.Value, dtpTo.Value);
                        valueColumn = "Сума";
                        chartType = SeriesChartType.Column;
                        break;
                    case 2:
                        table = reportRepository.SalesByMonth(dtpFrom.Value, dtpTo.Value);
                        valueColumn = "Сума";
                        chartType = SeriesChartType.Line;
                        break;
                    default:
                        table = reportRepository.StockByBrand();
                        valueColumn = "Авто в наявності";
                        chartType = SeriesChartType.Column;
                        break;
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Помилка бази даних: " + ex.Message, "AutoSalon",
                                MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            FillTable(table);
            FillChart(table, valueColumn, chartType);
            FillTotal(table);
        }

        // Таблиця будується з DataTable: стовпці і рядки беруться прямо з результату запиту
        private void FillTable(DataTable table)
        {
            listReport.BeginUpdate();
            listReport.Columns.Clear();
            listReport.Items.Clear();

            foreach (DataColumn column in table.Columns)
                listReport.Columns.Add(column.ColumnName, 180);

            foreach (DataRow row in table.Rows)
            {
                ListViewItem item = new ListViewItem(FormatValue(row[0]));
                for (int i = 1; i < table.Columns.Count; i++)
                    item.SubItems.Add(FormatValue(row[i]));
                listReport.Items.Add(item);
            }
            listReport.EndUpdate();
        }

        private void FillChart(DataTable table, string valueColumn, SeriesChartType chartType)
        {
            chart.Series.Clear();
            Series series = new Series(valueColumn)
            {
                ChartType = chartType,
                IsValueShownAsLabel = chartType != SeriesChartType.Pie
            };

            // X — перший стовпець (марка / менеджер / місяць), Y — обраний стовпець
            foreach (DataRow row in table.Rows)
                series.Points.AddXY(row[0].ToString(), Convert.ToDouble(row[valueColumn]));

            if (chartType == SeriesChartType.Pie)
                series.Label = "#PERCENT{P0}";   // на секторах — відсотки

            chart.Series.Add(series);
        }

        private void FillTotal(DataTable table)
        {
            if (table.Rows.Count == 0)
            {
                lblTotal.Text = "За обраний період даних немає.  ";
                return;
            }

            // Сума по стовпцю «Сума» (або «Вартість» для складу)
            string sumColumn = table.Columns.Contains("Сума") ? "Сума" : "Вартість";
            decimal total = 0;
            foreach (DataRow row in table.Rows)
                total += Convert.ToDecimal(row[sumColumn]);
            lblTotal.Text = "Разом: " + total.ToString("N2") + "  ";
        }

        // Гроші — з роздільниками і 2 знаками, решта — як є
        private string FormatValue(object value)
        {
            if (value is decimal money)
                return money.ToString("N2");
            return value.ToString();
        }
    }
}
