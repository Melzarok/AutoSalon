using System;
using System.Data;
using System.Data.SqlClient;

namespace AutoSalonDesktop.Data
{
    public class ReportRepository
    {
        private readonly Database database;

        public ReportRepository(Database database)
        {
            this.database = database;
        }

        // ROLLUP додає рядок «Разом»
        public DataTable SalesByBrand(DateTime from, DateTime to)
        {
            return database.ExecuteQuery(
                @"SELECT CASE WHEN GROUPING(b.name_brand) = 1 THEN N'Разом'
                              ELSE b.name_brand END AS [Марка],
                         COUNT(*) AS [Продажів],
                         SUM(s.sale_price) AS [Сума]
                  FROM Sale s
                  JOIN Car c   ON c.id_car = s.id_car
                  JOIN Model m ON m.id_model = c.id_model
                  JOIN Brand b ON b.id_brand = m.id_brand
                  WHERE s.sale_date BETWEEN @from AND @to
                  GROUP BY ROLLUP (b.name_brand)
                  HAVING COUNT(*) > 0
                  ORDER BY GROUPING(b.name_brand), [Сума] DESC",
                Period(from, to));
        }

        // RANK - місце, SUM() OVER () - загальна сума для частки
        public DataTable SalesByManager(DateTime from, DateTime to)
        {
            return database.ExecuteQuery(
                @"SELECT u.login AS [Менеджер],
                         RANK() OVER (ORDER BY SUM(s.sale_price) DESC) AS [Місце],
                         COUNT(*) AS [Продажів],
                         SUM(s.sale_price) AS [Сума],
                         CAST(100.0 * SUM(s.sale_price) / SUM(SUM(s.sale_price)) OVER ()
                              AS numeric(5,1)) AS [Частка, %],
                         AVG(s.sale_price) AS [Середня ціна]
                  FROM Sale s
                  JOIN AppUser u ON u.id_user = s.id_manager
                  WHERE s.sale_date BETWEEN @from AND @to
                  GROUP BY u.login
                  ORDER BY [Сума] DESC",
                Period(from, to));
        }

        public DataTable SalesByMonth(DateTime from, DateTime to)
        {
            // char(7) залишає рррр-мм
            return database.ExecuteQuery(
                @"SELECT CONVERT(char(7), s.sale_date, 120) AS [Місяць],
                         COUNT(*) AS [Продажів],
                         SUM(s.sale_price) AS [Сума]
                  FROM Sale s
                  WHERE s.sale_date BETWEEN @from AND @to
                  GROUP BY CONVERT(char(7), s.sale_date, 120)
                  ORDER BY [Місяць]",
                Period(from, to));
        }

        public DataTable StockByBrand()
        {
            return database.ExecuteQuery(
                @"SELECT b.name_brand AS [Марка],
                         COUNT(*) AS [Авто в наявності],
                         SUM(c.price) AS [Вартість]
                  FROM Car c
                  JOIN Model m ON m.id_model = c.id_model
                  JOIN Brand b ON b.id_brand = m.id_brand
                  WHERE c.status = 'in_stock'
                  GROUP BY b.name_brand
                  ORDER BY [Авто в наявності] DESC");
        }

        // корельований підзапит: середня ціна марки цього авто
        public DataTable CarsAboveBrandAverage()
        {
            return database.ExecuteQuery(
                @"SELECT v.name_brand AS [Марка],
                         v.name_model AS [Модель],
                         v.name_color AS [Колір],
                         v.year_made AS [Рік],
                         v.price AS [Ціна]
                  FROM V_CarFull v
                  WHERE v.status = 'in_stock'
                    AND v.price > (SELECT AVG(v2.price)
                                   FROM V_CarFull v2
                                   WHERE v2.name_brand = v.name_brand)
                  ORDER BY v.name_brand, v.price DESC");
        }

        public DataTable Brands()
        {
            return database.ExecuteQuery(
                @"SELECT name_brand AS id, name_brand AS title
                  FROM Brand
                  ORDER BY name_brand");
        }

        public DataTable Models()
        {
            return database.ExecuteQuery(
                @"SELECT DISTINCT m.id_model AS id, b.name_brand + ' ' + m.name_model AS title
                  FROM Model m
                  JOIN Brand b    ON b.id_brand = m.id_brand
                  JOIN Car c      ON c.id_model = m.id_model
                  JOIN TechSpec t ON t.id_car = c.id_car
                  ORDER BY title");
        }

        public DataTable TechData(int modelId)
        {
            return database.ExecuteQuery(
                @"SELECT DISTINCT c.year_made AS [Рік],
                         t.body_type AS [Кузов],
                         t.doors AS [Двері],
                         t.seats AS [Місця],
                         t.engine_type AS [Двигун],
                         t.engine_position AS [Розташування],
                         t.engine_volume AS [Об'єм, л],
                         t.engine_power AS [Потужність, кВт]
                  FROM Car c
                  JOIN TechSpec t ON t.id_car = c.id_car
                  WHERE c.id_model = @model
                  ORDER BY [Рік]",
                new SqlParameter("@model", modelId));
        }

        public DataTable SoldModels(string brand, DateTime from, DateTime to)
        {
            DataTable table = database.ExecuteQuery(
                "EXEC SP_SoldModelsByBrand @brand = @name, @date_from = @from, @date_to = @to",
                new SqlParameter("@name", brand),
                new SqlParameter("@from", from.Date),
                new SqlParameter("@to", to.Date));

            table.Columns["model"].ColumnName = "Модель";
            table.Columns["sold_count"].ColumnName = "Продажів";
            table.Columns["total_sum"].ColumnName = "Сума";
            table.Columns["first_sale"].ColumnName = "Перший продаж";
            table.Columns["last_sale"].ColumnName = "Останній продаж";
            return table;
        }

        public DataTable ClientsByPaymentType(string paymentType, DateTime from, DateTime to)
        {
            return database.ExecuteQuery(
                @"SELECT cl.last_name + ' ' + cl.first_name AS [Клієнт],
                         cl.phone AS [Телефон],
                         b.name_brand + ' ' + m.name_model AS [Авто],
                         s.sale_date AS [Дата],
                         CASE s.payment_method WHEN 'cash' THEN N'готівка' ELSE N'перерахунок' END AS [Спосіб оплати],
                         s.sale_price AS [Сума]
                  FROM Sale s
                  JOIN Client cl ON cl.id_client = s.id_client
                  JOIN Car c     ON c.id_car = s.id_car
                  JOIN Model m   ON m.id_model = c.id_model
                  JOIN Brand b   ON b.id_brand = m.id_brand
                  WHERE s.payment_type = @type AND s.sale_date BETWEEN @from AND @to
                  ORDER BY [Клієнт], [Дата]",
                new SqlParameter("@type", paymentType),
                new SqlParameter("@from", from.Date),
                new SqlParameter("@to", to.Date));
        }

        private SqlParameter[] Period(DateTime from, DateTime to)
        {
            return new SqlParameter[]
            {
                new SqlParameter("@from", from.Date),
                new SqlParameter("@to", to.Date)
            };
        }
    }
}
