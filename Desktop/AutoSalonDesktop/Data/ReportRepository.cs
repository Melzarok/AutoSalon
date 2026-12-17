using System;
using System.Data;
using System.Data.SqlClient;

namespace AutoSalonDesktop.Data
{
    // Звіти: усі підрахунки робить SQL (GROUP BY), результат — DataTable.
    // Назви стовпців задані в SQL українською — вони ж стають заголовками таблиці у формі
    public class ReportRepository
    {
        private readonly Database database;

        public ReportRepository(Database database)
        {
            this.database = database;
        }

        public DataTable SalesByBrand(DateTime from, DateTime to)
        {
            return database.ExecuteQuery(
                @"SELECT b.name_brand AS [Марка],
                         COUNT(*) AS [Продажів],
                         SUM(s.sale_price) AS [Сума]
                  FROM Sale s
                  JOIN Car c   ON c.id_car = s.id_car
                  JOIN Model m ON m.id_model = c.id_model
                  JOIN Brand b ON b.id_brand = m.id_brand
                  WHERE s.sale_date BETWEEN @from AND @to
                  GROUP BY b.name_brand
                  ORDER BY [Сума] DESC",
                Period(from, to));
        }

        public DataTable SalesByManager(DateTime from, DateTime to)
        {
            return database.ExecuteQuery(
                @"SELECT u.login AS [Менеджер],
                         COUNT(*) AS [Продажів],
                         SUM(s.sale_price) AS [Сума],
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
            // CONVERT(..., 120) дає 'рррр-мм-дд'; char(7) залишає 'рррр-мм'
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
