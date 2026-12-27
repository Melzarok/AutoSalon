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

            // після «Змінити користувача» знову показуємо вхід
            while (true)
            {
                Models.User user;
                using (Forms.LoginForm loginForm = new Forms.LoginForm(userRepository))
                {
                    if (loginForm.ShowDialog() != DialogResult.OK)
                        return;
                    user = loginForm.LoggedUser;
                }

                using (Forms.MainForm mainForm = new Forms.MainForm(user, database))
                {
                    mainForm.ShowDialog();
                    if (!mainForm.LogoutRequested)
                        return;
                }
            }
        }
    }
}