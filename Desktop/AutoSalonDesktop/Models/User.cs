namespace AutoSalonDesktop.Models
{
    public enum UserRole
    {
        Client,
        Manager,
        Director,
        Admin
    }

    public class User : EntityBase
    {
        public string Login { get; private set; }
        public UserRole Role { get; private set; }

        // false — обліковий запис заблоковано (співробітник звільнився): увійти не можна,
        // але запис і його продажі залишаються в базі
        public bool IsActive { get; private set; }

        public User(int id, string login, UserRole role, bool isActive = true) : base(id)
        {
            Login = login;
            Role = role;
            IsActive = isActive;
        }

        public string StatusText => IsActive ? "Активний" : "Заблоковано";

        public string RoleText
        {
            get
            {
                switch (Role)
                {
                    case UserRole.Manager: return "Менеджер";
                    case UserRole.Director: return "Керівник";
                    case UserRole.Admin: return "Адміністратор";
                    default: return "Клієнт";
                }
            }
        }

        // Права за роллю — форми ховають кнопки, якщо права немає
        public bool CanSell => Role == UserRole.Manager || Role == UserRole.Admin;
        public bool CanEditClients => Role == UserRole.Manager || Role == UserRole.Admin;
        public bool CanViewReports => Role == UserRole.Director || Role == UserRole.Admin;
        public bool CanManageUsers => Role == UserRole.Admin;

        public override string DisplayName => Login + " (" + RoleText + ")";
    }
}