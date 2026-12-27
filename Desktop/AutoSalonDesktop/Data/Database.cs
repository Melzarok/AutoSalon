using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace AutoSalonDesktop.Data
{
    public class Database
    {
        private readonly string connectionString;

        public Database()
        {
            connectionString = ConfigurationManager.ConnectionStrings["AutoSalon"].ConnectionString;
        }

        public bool TestConnection(out string error)
        {
            try
            {
                using (SqlConnection connection = new SqlConnection(connectionString))
                {
                    connection.Open();
                }
                error = null;
                return true;
            }
            catch (SqlException ex)
            {
                error = ex.Message;
                return false;
            }
        }

        // для SELECT
        public DataTable ExecuteQuery(string sql, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(connectionString))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.AddRange(parameters);
                SqlDataAdapter adapter = new SqlDataAdapter(command);
                DataSet dataSet = new DataSet();
                adapter.Fill(dataSet, "Result");
                return dataSet.Tables["Result"];
            }
        }

        // для INSERT, UPDATE, DELETE
        public int ExecuteNonQuery(string sql, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(connectionString))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.AddRange(parameters);
                connection.Open();
                return command.ExecuteNonQuery();
            }
        }

        // одне значення: id нового запису або COUNT
        public object ExecuteScalar(string sql, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = new SqlConnection(connectionString))
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                command.Parameters.AddRange(parameters);
                connection.Open();
                return command.ExecuteScalar();
            }
        }
    }
}