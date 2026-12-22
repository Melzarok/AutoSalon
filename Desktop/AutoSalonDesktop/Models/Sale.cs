using System;

namespace AutoSalonDesktop.Models
{
    public enum PaymentMethod
    {
        Transfer,
        Cash
    }

    public enum PaymentType
    {
        Credit,
        Full
    }

    public class Sale : EntityBase, IValidatable
    {
        public int CarId { get; set; }
        public int ClientId { get; set; }
        public int ManagerId { get; set; }
        public DateTime Date { get; set; }
        public bool Delivery { get; set; }
        public PaymentMethod Method { get; set; }
        public PaymentType Type { get; set; }
        public decimal Price { get; set; }

        // Для показу у списках (заповнюються при читанні з бази)
        public string CarName { get; set; }
        public string ClientName { get; set; }
        public string ManagerLogin { get; set; }

        public Sale(int id) : base(id)
        {
            Date = DateTime.Today;
        }

        public string MethodText => Method == PaymentMethod.Transfer ? "Перерахування" : "Готівка";
        public string TypeText => Type == PaymentType.Credit ? "Кредит" : "Одразу";

        public bool Validate(out string error)
        {
            if (CarId <= 0) { error = "Оберіть автомобіль."; return false; }
            if (ClientId <= 0) { error = "Оберіть клієнта."; return false; }
            if (ManagerId <= 0) { error = "Не визначено менеджера."; return false; }
            if (Price <= 0) { error = "Ціна продажу має бути більшою за 0."; return false; }
            if (Date > DateTime.Today) { error = "Дата продажу не може бути в майбутньому."; return false; }
            error = null;
            return true;
        }

        public override string DisplayName => Date.ToShortDateString() + " — " + CarName + " — " + ClientName;
    }
}