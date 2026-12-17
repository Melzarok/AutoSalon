using System.Text.RegularExpressions;

namespace AutoSalonDesktop.Models
{
    public class Client : EntityBase, IValidatable
    {
        public string LastName { get; set; }
        public string FirstName { get; set; }
        public string MiddleName { get; set; }
        public string PassportSeries { get; set; }
        public string PassportNumber { get; set; }
        public string Address { get; set; }
        public string Phone { get; set; }
        public string Email { get; set; }

        public Client(int id) : base(id)
        {
        }

        public string FullName => (LastName + " " + FirstName + " " + MiddleName).Trim();

        public bool HasPassport => !string.IsNullOrWhiteSpace(PassportNumber);

        public bool Validate(out string error)
        {
            if (string.IsNullOrWhiteSpace(LastName) || string.IsNullOrWhiteSpace(FirstName))
            {
                error = "Вкажіть прізвище та ім'я.";
                return false;
            }
            if (string.IsNullOrWhiteSpace(Phone) || !Regex.IsMatch(Phone, @"^\+380\d{9}$"))
            {
                error = "Телефон у форматі +380XXXXXXXXX.";
                return false;
            }
            if (string.IsNullOrWhiteSpace(Email) || !Email.Contains("@"))
            {
                error = "Некоректний email.";
                return false;
            }
            bool hasSeries = !string.IsNullOrWhiteSpace(PassportSeries);
            if (hasSeries != HasPassport)
            {
                error = "Заповніть і серію, і номер паспорта (або залиште обидва порожніми).";
                return false;
            }
            if (HasPassport && (!Regex.IsMatch(PassportSeries, @"^[А-ЯІЇЄҐ]{2}$") || !Regex.IsMatch(PassportNumber, @"^\d{6}$")))
            {
                error = "Паспорт: серія — 2 великі літери, номер — 6 цифр.";
                return false;
            }
            error = null;
            return true;
        }

        public override string DisplayName => FullName;
    }
}