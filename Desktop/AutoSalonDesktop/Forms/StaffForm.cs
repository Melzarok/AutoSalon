using System;
using System.Data.SqlClient;
using System.Drawing;
using System.Text.RegularExpressions;
using System.Windows.Forms;
using AutoSalonDesktop.Data;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Forms
{
    // Новий обліковий запис співробітника (відкриває лише адміністратор)
    public class StaffForm : Form
    {
        private readonly UserRepository userRepository;

        private TextBox txtLogin, txtPassword, txtConfirm;
        private ComboBox cmbRole;
        private Label lblError;

        public User Result { get; private set; }

        public StaffForm(UserRepository userRepository)
        {
            this.userRepository = userRepository;
            BuildInterface();
        }

        private void BuildInterface()
        {
            Text = "Новий співробітник";
            Font = new Font("Segoe UI", 10);
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            StartPosition = FormStartPosition.CenterParent;
            ClientSize = new Size(440, 270);

            txtLogin = new TextBox();
            AddRow("Логін:", txtLogin, 0);
            txtPassword = new TextBox { UseSystemPasswordChar = true };
            AddRow("Пароль:", txtPassword, 1);
            txtConfirm = new TextBox { UseSystemPasswordChar = true };
            AddRow("Повтор пароля:", txtConfirm, 2);

            cmbRole = new ComboBox { DropDownStyle = ComboBoxStyle.DropDownList };
            cmbRole.Items.AddRange(new object[] { "Менеджер", "Керівник", "Адміністратор" });
            cmbRole.SelectedIndex = 0;
            AddRow("Роль:", cmbRole, 3);

            lblError = new Label { Location = new Point(14, 166), Size = new Size(410, 44), ForeColor = Color.Firebrick };
            Controls.Add(lblError);

            Button btnSave = new Button { Text = "Створити", Location = new Point(214, 222), Size = new Size(100, 32) };
            btnSave.Click += BtnSave_Click;
            Button btnCancel = new Button
            {
                Text = "Скасувати",
                Location = new Point(324, 222),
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
            control.Width = 274;
            Controls.Add(control);
        }

        private void BtnSave_Click(object sender, EventArgs e)
        {
            string login = txtLogin.Text.Trim();

            // Логін латиницею: стовпець login у базі varchar, кирилиця там не зберігається
            if (!Regex.IsMatch(login, @"^[A-Za-z0-9._]{3,30}$"))
            {
                lblError.Text = "Логін: 3–30 символів, латинські літери, цифри, крапка або _.";
                return;
            }
            if (txtPassword.Text.Length < 6)
            {
                lblError.Text = "Пароль має містити щонайменше 6 символів.";
                return;
            }
            if (txtPassword.Text != txtConfirm.Text)
            {
                lblError.Text = "Паролі не збігаються.";
                return;
            }

            UserRole role;
            switch (cmbRole.SelectedIndex)
            {
                case 1: role = UserRole.Director; break;
                case 2: role = UserRole.Admin; break;
                default: role = UserRole.Manager; break;
            }

            try
            {
                // Пароль у базу не потрапляє: AddStaff зберігає лише BCrypt-хеш
                Result = userRepository.AddStaff(login, txtPassword.Text, role);
                DialogResult = DialogResult.OK;
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                lblError.Text = "Співробітник з таким логіном уже існує.";
            }
            catch (Exception ex)
            {
                lblError.Text = "Помилка бази даних: " + ex.Message;
            }
        }
    }
}
