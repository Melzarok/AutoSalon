using System;
using System.Data;
using System.Data.SqlClient;
using AutoSalonDesktop.Collections;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Data
{
    public class SaleRepository
    {
        private readonly Database database;

        public SaleRepository(Database database)
        {
            this.database = database;
        }

        public SaleCollection LoadAll()
        {
            DataTable table = database.ExecuteQuery(
                @"SELECT s.id_sale, s.id_car, s.id_client, s.id_manager, s.sale_date, s.delivery,
                         s.payment_method, s.payment_type, s.sale_price,
                         b.name_brand + ' ' + m.name_model AS car_name,
                         cl.last_name + ' ' + cl.first_name AS client_name,
                         u.login AS manager_login
                  FROM Sale s
                  JOIN Car c      ON c.id_car = s.id_car
                  JOIN Model m    ON m.id_model = c.id_model
                  JOIN Brand b    ON b.id_brand = m.id_brand
                  JOIN Client cl  ON cl.id_client = s.id_client
                  JOIN AppUser u  ON u.id_user = s.id_manager
                  ORDER BY s.sale_date DESC");

            SaleCollection sales = new SaleCollection();
            foreach (DataRow row in table.Rows)
            {
                sales.Add(new Sale((int)row["id_sale"])
                {
                    CarId = (int)row["id_car"],
                    ClientId = (int)row["id_client"],
                    ManagerId = (int)row["id_manager"],
                    Date = (DateTime)row["sale_date"],
                    Delivery = (bool)row["delivery"],
                    Method = (string)row["payment_method"] == "cash" ? PaymentMethod.Cash : PaymentMethod.Transfer,
                    Type = (string)row["payment_type"] == "credit" ? PaymentType.Credit : PaymentType.Full,
                    Price = (decimal)row["sale_price"],
                    CarName = (string)row["car_name"],
                    ClientName = (string)row["client_name"],
                    ManagerLogin = (string)row["manager_login"]
                });
            }
            return sales;
        }

        // Оформлення продажу. Статус авто 'sold' ставить тригер TR_Sale_Insert у базі
        public bool Add(Sale sale, out string error)
        {
            if (!sale.Validate(out error))
                return false;
            try
            {
                object id = database.ExecuteScalar(
                    @"INSERT INTO Sale (id_car, id_client, id_manager, sale_date, delivery,
                                        payment_method, payment_type, sale_price)
                      VALUES (@car, @client, @manager, @date, @delivery, @method, @type, @price);
                      SELECT CAST(SCOPE_IDENTITY() AS int);",
                    new SqlParameter("@car", sale.CarId),
                    new SqlParameter("@client", sale.ClientId),
                    new SqlParameter("@manager", sale.ManagerId),
                    new SqlParameter("@date", sale.Date.Date),
                    new SqlParameter("@delivery", sale.Delivery),
                    new SqlParameter("@method", sale.Method == PaymentMethod.Cash ? "cash" : "transfer"),
                    new SqlParameter("@type", sale.Type == PaymentType.Credit ? "credit" : "full"),
                    new SqlParameter("@price", sale.Price));
                sale.AssignId((int)id);
                return true;
            }
            catch (SqlException ex) when (ex.Number >= 50000)
            {
                error = ex.Message;   // текст помилки з тригера
                return false;
            }
        }
    }
}