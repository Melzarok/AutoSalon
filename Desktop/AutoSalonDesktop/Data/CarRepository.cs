using System;
using System.Data;
using AutoSalonDesktop.Collections;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Data
{
    public class CarRepository
    {
        private readonly Database database;

        public CarRepository(Database database)
        {
            this.database = database;
        }

        // Усі авто з назвами марки, моделі, кольору й країни (JOIN довідників)
        public CarCollection LoadAll()
        {
            DataTable table = database.ExecuteQuery(
                @"SELECT c.id_car, b.name_brand, m.name_model, col.name_color, co.name_country,
                         c.year_made, c.price, c.condition, c.mileage, c.status, c.arrival_date
                  FROM Car c
                  JOIN Model m    ON m.id_model = c.id_model
                  JOIN Brand b    ON b.id_brand = m.id_brand
                  JOIN Color col  ON col.id_color = c.id_color
                  JOIN Country co ON co.id_country = c.id_country
                  ORDER BY b.name_brand, m.name_model, c.id_car");

            CarCollection cars = new CarCollection();
            foreach (DataRow row in table.Rows)
            {
                cars.Add(new Car(
                    (int)row["id_car"],
                    (string)row["name_brand"],
                    (string)row["name_model"],
                    (string)row["name_color"],
                    (string)row["name_country"],
                    Convert.ToInt32(row["year_made"]),
                    (decimal)row["price"],
                    (string)row["condition"] == "new",
                    (int)row["mileage"],
                    ParseStatus((string)row["status"]),
                    row["arrival_date"] == DBNull.Value ? (DateTime?)null : (DateTime)row["arrival_date"]));
            }
            return cars;
        }

        private CarStatus ParseStatus(string status)
        {
            switch (status)
            {
                case "expected": return CarStatus.Expected;
                case "sold": return CarStatus.Sold;
                default: return CarStatus.InStock;
            }
        }
    }
}