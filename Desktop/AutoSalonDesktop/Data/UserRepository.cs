using System.Data;
using System.Data.SqlClient;
using AutoSalonDesktop.Collections;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Data
{
    public class UserRepository
    {
        private readonly Database database;

        public UserRepository(Database database)
        {
            this.database = database;
        }

        // Вхід співробітника: повертає User або null (причина — в error)
        public User Login(string login, string password, out string error)
        {
            DataTable table = database.ExecuteQuery(
                "SELECT id_user, login, password_hash, role, is_active FROM AppUser WHERE login = @login",
                new SqlParameter("@login", login.Trim()));

            if (table.Rows.Count == 0 ||
                !BCrypt.Net.BCrypt.Verify(password, (string)table.Rows[0]["password_hash"]))
            {
                error = "Невірний логін або пароль.";
                return null;
            }

            DataRow row = table.Rows[0];
            UserRole role = ParseRole((string)row["role"]);
            if (role == UserRole.Client)
            {
                error = "Клієнти працюють через сайт. Програма — лише для співробітників.";
                return null;
            }
            if (!(bool)row["is_active"])
            {
                error = "Обліковий запис заблоковано. Зверніться до адміністратора.";
                return null;
            }

            error = null;
            return new User((int)row["id_user"], (string)row["login"], role);
        }

        // Список співробітників (для адміністратора)
        public UserCollection GetStaff()
        {
            DataTable table = database.ExecuteQuery(
                "SELECT id_user, login, role, is_active FROM AppUser WHERE role <> 'client' ORDER BY role, login");

            UserCollection users = new UserCollection();
            foreach (DataRow row in table.Rows)
            {
                users.Add(new User((int)row["id_user"], (string)row["login"],
                                   ParseRole((string)row["role"]), (bool)row["is_active"]));
            }
            return users;
        }

        // Блокування / розблокування. Запис не видаляється — продажі співробітника залишаються
        public void SetActive(User user, bool active)
        {
            database.ExecuteNonQuery(
                "UPDATE AppUser SET is_active = @active WHERE id_user = @id",
                new SqlParameter("@active", active),
                new SqlParameter("@id", user.Id));
        }

        // Повне видалення — лише для запису без продажів (наприклад, створеного помилково)
        public bool Delete(User user, out string error)
        {
            try
            {
                database.ExecuteNonQuery("DELETE FROM AppUser WHERE id_user = @id",
                    new SqlParameter("@id", user.Id));
                error = null;
                return true;
            }
            catch (SqlException ex) when (ex.Number == 547)
            {
                error = "Не можна видалити: у співробітника є продажі. Заблокуйте обліковий запис.";
                return false;
            }
        }

        // Новий співробітник: пароль зберігаємо лише у вигляді хешу
        public User AddStaff(string login, string password, UserRole role)
        {
            string hash = BCrypt.Net.BCrypt.HashPassword(password);
            object id = database.ExecuteScalar(
                "INSERT INTO AppUser (login, password_hash, role) VALUES (@login, @hash, @role); " +
                "SELECT CAST(SCOPE_IDENTITY() AS int);",
                new SqlParameter("@login", login.Trim()),
                new SqlParameter("@hash", hash),
                new SqlParameter("@role", RoleToDb(role)));
            return new User((int)id, login.Trim(), role);
        }

        private UserRole ParseRole(string role)
        {
            switch (role)
            {
                case "manager": return UserRole.Manager;
                case "director": return UserRole.Director;
                case "admin": return UserRole.Admin;
                default: return UserRole.Client;
            }
        }

        private string RoleToDb(UserRole role)
        {
            switch (role)
            {
                case UserRole.Manager: return "manager";
                case UserRole.Director: return "director";
                case UserRole.Admin: return "admin";
                default: return "client";
            }
        }
    }
}