using System;
using System.Windows.Forms;

namespace AutoSalonDesktop
{
    internal static class Program
    {
        [STAThread]
        static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);

            Data.Database database = new Data.Database();
            if (!database.TestConnection(out string error))
            {
                MessageBox.Show("Не вдалося підключитися до бази даних:\n" + error,
                                "AutoSalon", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            Data.UserRepository userRepository = new Data.UserRepository(database);

            // Цикл: вхід -> головне вікно -> (якщо «Змінити користувача») знову вхід
            while (true)
            {
                Models.User user;
                using (Forms.LoginForm loginForm = new Forms.LoginForm(userRepository))
                {
                    if (loginForm.ShowDialog() != DialogResult.OK)
                        return;   // закрили вікно входу — програма завершується
                    user = loginForm.LoggedUser;
                }

                using (Forms.MainForm mainForm = new Forms.MainForm(user, database))
                {
                    mainForm.ShowDialog();
                    if (!mainForm.LogoutRequested)
                        return;   // натиснули «Вихід» або хрестик — програма завершується
                }
            }
        }
    }
}