using System;
using System.Drawing;
using System.Windows.Forms;
using AutoSalonDesktop.Collections;
using AutoSalonDesktop.Data;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Forms
{
    // Оформлення продажу: авто в наявності + клієнт з паспортом
    public class SaleForm : Form
    {
        private readonly SaleRepository saleRepository;
        private readonly User manager;

        private ComboBox cmbCar, cmbClient, cmbMethod, cmbType;
        private DateTimePicker dtpDate;
        private NumericUpDown numPrice;
        private CheckBox chkDelivery;
        private Label lblError;
        private Button btnSave;

        public SaleForm(SaleRepository saleRepository, User manager, CarCollection cars, ClientCollection clients)
        {
            this.saleRepository = saleRepository;
            this.manager = manager;
            BuildInterface();
            FillLists(cars, clients);
        }

        private void BuildInterface()
        {
            Text = "Оформлення продажу — " + manager.Login;
            Font = new Font("Segoe UI", 10);
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            StartPosition = FormStartPosition.CenterParent;
            ClientSize = new Size(530, 390);

            cmbCar = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList };
            cmbCar.SelectedIndexChanged += CmbCar_SelectedIndexChanged;
            AddRow("Автомобіль:", cmbCar, 0);

            cmbClient = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList };
            AddRow("Клієнт:", cmbClient, 1);

            dtpDate = new DateTimePicker { Format = DateTimePickerFormat.Short, MaxDate = DateTime.Today, Value = DateTime.Today };
            AddRow("Дата продажу:", dtpDate, 2);

            numPrice = new NumericUpDown
            {
                Maximum = 99999999,
                DecimalPlaces = 2,
                ThousandsSeparator = true,
                Increment = 1000
            };
            AddRow("Ціна продажу:", numPrice, 3);

            cmbMethod = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList };
            cmbMethod.Items.AddRange(new object[] { "Перерахування", "Готівка" });
            cmbMethod.SelectedIndex = 0;
            AddRow("Спосіб оплати:", cmbMethod, 4);

            cmbType = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList };
            cmbType.Items.AddRange(new object[] { "Одразу", "Кредит" });
            cmbType.SelectedIndex = 0;
            AddRow("Вид оплати:", cmbType, 5);

            chkDelivery = new CheckBox { Text = "Доставка", Location = new Point(150, 14 + 6 * 38), AutoSize = true };
            Controls.Add(chkDelivery);

            lblError = new Label { Location = new Point(14, 285), Size = new Size(500, 50), ForeColor = Color.Firebrick };
            Controls.Add(lblError);

            btnSave = new Button { Text = "Оформити", Location = new Point(304, 345), Size = new Size(100, 32) };
            btnSave.Click += BtnSave_Click;
            Button btnCancel = new Button
            {
                Text = "Скасувати",
                Location = new Point(414, 345),
                Size = new Size(100, 32),
                DialogResult = DialogResult.Cancel
            };
            AcceptButton = btnSave;
            CancelButton = btnCancel;
            Controls.Add(btnSave);
            Controls.Add(btnCancel);
        }

        private void AddRow(string caption, Control control, int row)
        {
            int y = 14 + row * 38;
            Controls.Add(new Label { Text = caption, Location = new Point(14, y + 3), AutoSize = true });
            control.Location = new Point(150, y);
            control.Width = 364;
            Controls.Add(control);
        }

        private void FillLists(CarCollection cars, ClientCollection clients)
        {
            // У ComboBox кладемо самі об'єкти; показується їхній ToString() -> DisplayName
            foreach (Car car in cars.GetAvailable())
                cmbCar.Items.Add(car);
            foreach (Client client in clients.GetWithPassport())
                cmbClient.Items.Add(client);

            if (cmbCar.Items.Count == 0 || cmbClient.Items.Count == 0)
            {
                lblError.Text = "Немає авто в наявності або клієнтів з паспортом.";
                btnSave.Enabled = false;
            }
        }

        // Обрали авто — підставляємо його ціну (менеджер може змінити, наприклад знижка)
        private void CmbCar_SelectedIndexChanged(object sender, EventArgs e)
        {
            Car car = cmbCar.SelectedItem as Car;
            if (car != null)
                numPrice.Value = Math.Min(car.Price, numPrice.Maximum);
        }

        private void BtnSave_Click(object sender, EventArgs e)
        {
            Car car = cmbCar.SelectedItem as Car;
            Client client = cmbClient.SelectedItem as Client;
            if (car == null || client == null)
            {
                lblError.Text = "Оберіть автомобіль і клієнта.";
                return;
            }

            // Доставка можлива лише за адресою клієнта
            if (chkDelivery.Checked && string.IsNullOrWhiteSpace(client.Address))
            {
                lblError.Text = "Для доставки в картці клієнта має бути вказана адреса.";
                return;
            }

            Sale sale = new Sale(0)
            {
                CarId = car.Id,
                ClientId = client.Id,
                ManagerId = manager.Id,   // продаж оформлює той, хто увійшов
                Date = dtpDate.Value.Date,
                Delivery = chkDelivery.Checked,
                Method = cmbMethod.SelectedIndex == 1 ? PaymentMethod.Cash : PaymentMethod.Transfer,
                Type = cmbType.SelectedIndex == 1 ? PaymentType.Credit : PaymentType.Full,
                Price = numPrice.Value
            };

            try
            {
                if (saleRepository.Add(sale, out string error))
                    DialogResult = DialogResult.OK;
                else
                    lblError.Text = error;
            }
            catch (Exception ex)
            {
                lblError.Text = "Помилка бази даних: " + ex.Message;
            }
        }
    }
}