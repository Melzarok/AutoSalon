using System;
using System.Drawing;
using System.Windows.Forms;
using AutoSalonDesktop.Data;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Forms
{
    // Додавання (client == null) або зміна даних клієнта
    public class ClientForm : Form
    {
        private readonly ClientRepository clientRepository;
        private readonly Client original;

        private TextBox txtLastName, txtFirstName, txtMiddleName, txtPhone,
                        txtEmail, txtSeries, txtNumber, txtAddress;
        private Label lblError;

        // Збережений клієнт (з Id із бази) — головна форма забирає його звідси
        public Client Result { get; private set; }

        public ClientForm(ClientRepository clientRepository, Client client)
        {
            this.clientRepository = clientRepository;
            original = client;
            BuildInterface();
            if (original != null)
                FillFields();
        }

        private void BuildInterface()
        {
            Text = original == null ? "Новий клієнт" : "Зміна даних клієнта";
            Font = new Font("Segoe UI", 10);
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            StartPosition = FormStartPosition.CenterParent;
            ClientSize = new Size(450, 410);

            txtLastName = AddField("Прізвище*:", 0);
            txtFirstName = AddField("Ім'я*:", 1);
            txtMiddleName = AddField("По батькові:", 2);
            txtPhone = AddField("Телефон*:", 3);
            txtEmail = AddField("Email*:", 4);
            txtSeries = AddField("Серія паспорта:", 5);
            txtNumber = AddField("Номер паспорта:", 6);
            txtAddress = AddField("Адреса:", 7);

            txtSeries.MaxLength = 2;
            txtSeries.CharacterCasing = CharacterCasing.Upper;   // серія завжди великими літерами
            txtNumber.MaxLength = 6;
            if (original == null)
                txtPhone.Text = "+380";

            lblError = new Label { Location = new Point(14, 290), Size = new Size(420, 60), ForeColor = Color.Firebrick };

            Button btnSave = new Button { Text = "Зберегти", Location = new Point(224, 362), Size = new Size(100, 32) };
            btnSave.Click += BtnSave_Click;
            Button btnCancel = new Button
            {
                Text = "Скасувати",
                Location = new Point(334, 362),
                Size = new Size(100, 32),
                DialogResult = DialogResult.Cancel   // закриває форму без збереження
            };
            AcceptButton = btnSave;   // Enter
            CancelButton = btnCancel; // Esc

            Controls.Add(lblError);
            Controls.Add(btnSave);
            Controls.Add(btnCancel);
        }

        // Підпис і поле вводу в рядку row (щоб не повторювати однаковий код 8 разів)
        private TextBox AddField(string caption, int row)
        {
            int y = 14 + row * 34;
            Controls.Add(new Label { Text = caption, Location = new Point(14, y + 3), AutoSize = true });
            TextBox box = new TextBox { Location = new Point(160, y), Width = 274 };
            Controls.Add(box);
            return box;
        }

        private void FillFields()
        {
            txtLastName.Text = original.LastName;
            txtFirstName.Text = original.FirstName;
            txtMiddleName.Text = original.MiddleName;
            txtPhone.Text = original.Phone;
            txtEmail.Text = original.Email;
            txtSeries.Text = original.PassportSeries;
            txtNumber.Text = original.PassportNumber;
            txtAddress.Text = original.Address;
        }

        private void BtnSave_Click(object sender, EventArgs e)
        {
            // Новий об'єкт з даних форми. Оригінал не чіпаємо, поки база не підтвердить збереження
            Client client = new Client(original == null ? 0 : original.Id)
            {
                LastName = txtLastName.Text.Trim(),
                FirstName = txtFirstName.Text.Trim(),
                MiddleName = txtMiddleName.Text.Trim(),
                Phone = txtPhone.Text.Trim(),
                Email = txtEmail.Text.Trim(),
                PassportSeries = txtSeries.Text.Trim(),
                PassportNumber = txtNumber.Text.Trim(),
                Address = txtAddress.Text.Trim()
            };

            try
            {
                string error;
                bool saved;
                if (original == null)
                    saved = clientRepository.Add(client, out error);
                else
                    saved = clientRepository.Update(client, out error);

                if (!saved)
                {
                    lblError.Text = error;
                    return;
                }

                Result = client;
                DialogResult = DialogResult.OK;
            }
            catch (Exception ex)
            {
                lblError.Text = "Помилка бази даних: " + ex.Message;
            }
        }
    }
}