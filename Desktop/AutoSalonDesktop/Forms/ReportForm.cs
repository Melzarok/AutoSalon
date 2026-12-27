using System;
using System.Data;
using System.Drawing;
using System.Windows.Forms;
using System.Windows.Forms.DataVisualization.Charting;
using AutoSalonDesktop.Data;

namespace AutoSalonDesktop.Forms
{
    public class ReportForm : Form
    {
        private readonly ReportRepository reportRepository;

        private ComboBox cmbReport, cmbParameter;
        private Label lblParameter;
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

            Panel top = new Panel { Dock = DockStyle.Top, Height = 80 };
            Label lblReport = new Label { Text = "Звіт:", Location = new Point(8, 13), AutoSize = true };
            cmbReport = new ComboBox { Location = new Point(52, 10), Width = 270, DropDownStyle = ComboBoxStyle.DropDownList };
            cmbReport.Items.AddRange(new object[]
            {
                "Продажі за марками",
                "Продажі за менеджерами",
                "Продажі за місяцями",
                "Авто в наявності за марками",
                "Технічні дані моделі",
                "Продані моделі марки",
                "Клієнти за видом оплати",
                "Авто дорожчі за середню ціну марки"
            });
            cmbReport.SelectedIndex = 0;
            cmbReport.SelectedIndexChanged += CmbReport_SelectedIndexChanged;

            Label lblFrom = new Label { Text = "з:", Location = new Point(336, 13), AutoSize = true };
            dtpFrom = new DateTimePicker
            {
                Location = new Point(360, 10),
                Width = 120,
                Format = DateTimePickerFormat.Short,
                Value = new DateTime(DateTime.Today.Year, 1, 1)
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

            lblParameter = new Label { Location = new Point(8, 49), AutoSize = true, Visible = false };
            cmbParameter = new ComboBox
            {
                Location = new Point(90, 46),
                Width = 232,
                DropDownStyle = ComboBoxStyle.DropDownList,
                Visible = false
            };

            top.Controls.AddRange(new Control[]
            {
                lblReport, cmbReport, lblFrom, dtpFrom, lblTo, dtpTo, btnBuild, lblParameter, cmbParameter
            });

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

            // Dock = Fill додавати першим
            Controls.Add(listReport);
            Controls.Add(chart);
            Controls.Add(lblTotal);
            Controls.Add(top);
        }

        private bool HasParameter(int index)
        {
            return index >= 4 && index <= 6;
        }

        // період потрібен тільки для звітів про продажі
        private void CmbReport_SelectedIndexChanged(object sender, EventArgs e)
        {
            int index = cmbReport.SelectedIndex;
            bool needsPeriod = index != 3 && index != 4 && index != 7;
            dtpFrom.Enabled = needsPeriod;
            dtpTo.Enabled = needsPeriod;

            lblParameter.Visible = HasParameter(index);
            cmbParameter.Visible = HasParameter(index);
            if (!HasParameter(index))
                return;

            try
            {
                DataTable items;
                if (index == 4)
                {
                    lblParameter.Text = "Модель:";
                    items = reportRepository.Models();
                }
                else if (index == 5)
                {
                    lblParameter.Text = "Марка:";
                    items = reportRepository.Brands();
                }
                else
                {
                    lblParameter.Text = "Оплата:";
                    items = PaymentTypes();
                }

                cmbParameter.DataSource = null;
                cmbParameter.DisplayMember = "title";
                cmbParameter.ValueMember = "id";
                cmbParameter.DataSource = items;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Помилка бази даних: " + ex.Message, "AutoSalon",
                                MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private DataTable PaymentTypes()
        {
            DataTable types = new DataTable();
            types.Columns.Add("id", typeof(string));
            types.Columns.Add("title", typeof(string));
            types.Rows.Add("credit", "Кредит");
            types.Rows.Add("full", "Повна оплата");
            return types;
        }

        private void BtnBuild_Click(object sender, EventArgs e)
        {
            if (dtpFrom.Value.Date > dtpTo.Value.Date)
            {
                MessageBox.Show("Дата «з» не може бути пізніше дати «по».", "AutoSalon");
                return;
            }

            if (HasParameter(cmbReport.SelectedIndex) && cmbParameter.SelectedValue == null)
            {
                MessageBox.Show("Оберіть параметр звіту.", "AutoSalon");
                return;
            }

            DataTable table;
            string valueColumn;
            SeriesChartType chartType;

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
                    case 3:
                        table = reportRepository.StockByBrand();
                        valueColumn = "Авто в наявності";
                        chartType = SeriesChartType.Column;
                        break;
                    case 4:
                        table = reportRepository.TechData((int)cmbParameter.SelectedValue);
                        valueColumn = null;
                        chartType = SeriesChartType.Column;
                        break;
                    case 5:
                        table = reportRepository.SoldModels((string)cmbParameter.SelectedValue,
                                                            dtpFrom.Value, dtpTo.Value);
                        valueColumn = "Продажів";
                        chartType = SeriesChartType.Column;
                        break;
                    case 6:
                        table = reportRepository.ClientsByPaymentType((string)cmbParameter.SelectedValue,
                                                                      dtpFrom.Value, dtpTo.Value);
                        valueColumn = null;
                        chartType = SeriesChartType.Column;
                        break;
                    default:
                        table = reportRepository.CarsAboveBrandAverage();
                        valueColumn = null;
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
            chart.Visible = valueColumn != null;
            if (valueColumn != null)
                FillChart(table, valueColumn, chartType);
            FillTotal(table);
        }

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

            foreach (DataRow row in table.Rows)
            {
                if (!IsTotalRow(row))
                    series.Points.AddXY(row[0].ToString(), Convert.ToDouble(row[valueColumn]));
            }

            if (chartType == SeriesChartType.Pie)
                series.Label = "#PERCENT{P0}";

            chart.Series.Add(series);

            // скидаємо шкалу від попереднього звіту
            ChartArea area = chart.ChartAreas["main"];
            area.AxisY.Minimum = double.NaN;
            area.AxisY.Maximum = double.NaN;
            area.AxisY.Interval = double.NaN;

            // для кількості тільки цілі поділки
            if (valueColumn == "Авто в наявності" || valueColumn == "Продажів")
            {
                double max = 0;
                foreach (DataPoint point in series.Points)
                    max = Math.Max(max, point.YValues[0]);
                area.AxisY.Interval = Math.Max(1, Math.Ceiling(max / 10));
            }
            area.RecalculateAxesScale();
        }

        // рядок «Разом» додає ROLLUP, на діаграму його не беремо
        private bool IsTotalRow(DataRow row)
        {
            return row[0].ToString() == "Разом";
        }

        private void FillTotal(DataTable table)
        {
            if (table.Rows.Count == 0)
            {
                lblTotal.Text = "Даних немає.  ";
                return;
            }

            if (!table.Columns.Contains("Сума") && !table.Columns.Contains("Вартість"))
            {
                lblTotal.Text = "Записів: " + table.Rows.Count + "  ";
                return;
            }

            string sumColumn = table.Columns.Contains("Сума") ? "Сума" : "Вартість";
            decimal total = 0;
            foreach (DataRow row in table.Rows)
            {
                if (!IsTotalRow(row))
                    total += Convert.ToDecimal(row[sumColumn]);
            }
            lblTotal.Text = "Разом: " + total.ToString("N2") + "  ";
        }

        private string FormatValue(object value)
        {
            if (value is decimal money)
                return money.ToString("N2");
            if (value is DateTime date)
                return date.ToShortDateString();
            return value.ToString();
        }
    }
}
