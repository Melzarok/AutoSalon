using System;
using System.Drawing;
using System.Windows.Forms;
using AutoSalonDesktop.Data;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Forms
{
    // Вікно входу співробітника. Після успішного входу в LoggedUser — користувач
    public class LoginForm : Form
    {
        private readonly UserRepository userRepository;
        private TextBox txtLogin;
        private TextBox txtPassword;
        private Label lblError;

        public User LoggedUser { get; private set; }

        public LoginForm(UserRepository userRepository)
        {
            this.userRepository = userRepository;
            BuildInterface();
        }

        private void BuildInterface()
        {
            Text = "AutoSalon — вхід";
            Font = new Font("Segoe UI", 10);
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            ClientSize = new Size(340, 210);

            GroupBox group = new GroupBox
            {
                Text = "Вхід для співробітників",
                Location = new Point(12, 10),
                Size = new Size(316, 150)
            };

            Label lblLogin = new Label { Text = "Логін:", Location = new Point(14, 34), AutoSize = true };
            txtLogin = new TextBox { Location = new Point(95, 31), Width = 205 };

            Label lblPassword = new Label { Text = "Пароль:", Location = new Point(14, 72), AutoSize = true };
            txtPassword = new TextBox { Location = new Point(95, 69), Width = 205, UseSystemPasswordChar = true };

            lblError = new Label { Location = new Point(14, 105), Size = new Size(290, 40), ForeColor = Color.Firebrick };

            group.Controls.AddRange(new Control[] { lblLogin, txtLogin, lblPassword, txtPassword, lblError });

            Button btnLogin = new Button { Text = "Увійти", Location = new Point(228, 170), Size = new Size(100, 30) };
            btnLogin.Click += BtnLogin_Click;   // підписка на подію натискання
            AcceptButton = btnLogin;            // Enter = натиснути «Увійти»

            Controls.Add(group);
            Controls.Add(btnLogin);
        }

        private void BtnLogin_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtLogin.Text) || txtPassword.Text.Length == 0)
            {
                lblError.Text = "Введіть логін і пароль.";
                return;
            }

            try
            {
                User user = userRepository.Login(txtLogin.Text, txtPassword.Text, out string error);
                if (user == null)
                {
                    lblError.Text = error;
                    txtPassword.Clear();
                    txtPassword.Focus();
                    return;
                }

                LoggedUser = user;
                DialogResult = DialogResult.OK;   // форма закривається і повертає OK
            }
            catch (Exception ex)
            {
                lblError.Text = "Помилка бази даних: " + ex.Message;
            }
        }
    }
}