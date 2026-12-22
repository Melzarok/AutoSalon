using System;
using System.Data;
using System.Data.SqlClient;
using AutoSalonDesktop.Collections;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Data
{
    public class ClientRepository
    {
        private readonly Database database;

        public ClientRepository(Database database)
        {
            this.database = database;
        }

        public ClientCollection LoadAll()
        {
            DataTable table = database.ExecuteQuery(
                @"SELECT id_client, last_name, first_name, middle_name, passport_series,
                         passport_number, address, phone, email
                  FROM Client
                  ORDER BY last_name, first_name");

            ClientCollection clients = new ClientCollection();
            foreach (DataRow row in table.Rows)
            {
                clients.Add(new Client((int)row["id_client"])
                {
                    LastName = Text(row["last_name"]),
                    FirstName = Text(row["first_name"]),
                    MiddleName = Text(row["middle_name"]),
                    PassportSeries = Text(row["passport_series"]),
                    PassportNumber = Text(row["passport_number"]),
                    Address = Text(row["address"]),
                    Phone = Text(row["phone"]),
                    Email = Text(row["email"])
                });
            }
            return clients;
        }

        public bool Add(Client client, out string error)
        {
            if (!client.Validate(out error))
                return false;
            try
            {
                object id = database.ExecuteScalar(
                    @"INSERT INTO Client (last_name, first_name, middle_name, passport_series,
                                          passport_number, address, phone, email)
                      VALUES (@last, @first, @middle, @series, @number, @address, @phone, @email);
                      SELECT CAST(SCOPE_IDENTITY() AS int);",
                    Parameters(client));
                client.AssignId((int)id);
                return true;
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                error = "Клієнт з таким email або паспортом уже існує.";
                return false;
            }
        }

        public bool Update(Client client, out string error)
        {
            if (!client.Validate(out error))
                return false;
            try
            {
                SqlParameter[] parameters = Parameters(client);
                Array.Resize(ref parameters, parameters.Length + 1);
                parameters[parameters.Length - 1] = new SqlParameter("@id", client.Id);

                database.ExecuteNonQuery(
                    @"UPDATE Client
                      SET last_name = @last, first_name = @first, middle_name = @middle,
                          passport_series = @series, passport_number = @number,
                          address = @address, phone = @phone, email = @email
                      WHERE id_client = @id",
                    parameters);
                return true;
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                error = "Клієнт з таким email або паспортом уже існує.";
                return false;
            }
        }

        public bool Delete(Client client, out string error)
        {
            try
            {
                database.ExecuteNonQuery("DELETE FROM Client WHERE id_client = @id",
                    new SqlParameter("@id", client.Id));
                error = null;
                return true;
            }
            catch (SqlException ex) when (ex.Number == 547)
            {
                error = "Не можна видалити: у клієнта є продажі або обліковий запис на сайті.";
                return false;
            }
        }

        private SqlParameter[] Parameters(Client c)
        {
            return new SqlParameter[]
            {
                new SqlParameter("@last", c.LastName.Trim()),
                new SqlParameter("@first", c.FirstName.Trim()),
                new SqlParameter("@middle", DbValue(c.MiddleName)),
                new SqlParameter("@series", DbValue(c.PassportSeries)),
                new SqlParameter("@number", DbValue(c.PassportNumber)),
                new SqlParameter("@address", DbValue(c.Address)),
                new SqlParameter("@phone", c.Phone.Trim()),
                new SqlParameter("@email", c.Email.Trim())
            };
        }

        // Порожній рядок у формі -> NULL у базі
        private object DbValue(string value)
        {
            return string.IsNullOrWhiteSpace(value) ? (object)DBNull.Value : value.Trim();
        }

        // NULL з бази -> null у C#
        private string Text(object value)
        {
            return value == DBNull.Value ? null : value.ToString().Trim();
        }
    }
}