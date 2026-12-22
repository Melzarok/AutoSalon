using System;

namespace AutoSalonDesktop.Models
{
    public enum CarStatus
    {
        InStock,
        Expected,
        Sold
    }

    public class Car : EntityBase
    {
        public string Brand { get; private set; }
        public string Model { get; private set; }
        public string Color { get; private set; }
        public string Country { get; private set; }
        public int Year { get; private set; }
        public decimal Price { get; private set; }
        public bool IsNew { get; private set; }
        public int Mileage { get; private set; }
        public CarStatus Status { get; private set; }
        public DateTime? ArrivalDate { get; private set; }

        public Car(int id, string brand, string model, string color, string country,
                   int year, decimal price, bool isNew, int mileage,
                   CarStatus status, DateTime? arrivalDate) : base(id)
        {
            Brand = brand;
            Model = model;
            Color = color;
            Country = country;
            Year = year;
            Price = price;
            IsNew = isNew;
            Mileage = mileage;
            Status = status;
            ArrivalDate = arrivalDate;
        }

        public string ConditionText => IsNew ? "Новий" : "З пробігом";

        public string StatusText
        {
            get
            {
                switch (Status)
                {
                    case CarStatus.InStock: return "У наявності";
                    case CarStatus.Expected:
                        return ArrivalDate.HasValue
                            ? "Очікується " + ArrivalDate.Value.ToShortDateString()
                            : "Очікується";
                    default: return "Продано";
                }
            }
        }

        public bool CanBeSold => Status == CarStatus.InStock;

        public override string DisplayName => Brand + " " + Model + ", " + Color + ", " + Year;
    }
}