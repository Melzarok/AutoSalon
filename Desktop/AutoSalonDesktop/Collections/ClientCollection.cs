using System.Collections.Generic;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Collections
{
    public class ClientCollection : EntityCollection<Client>
    {
        // Пошук за частиною ПІБ без урахування регістру ("шевч" знайде "Шевченко")
        public List<Client> FindByName(string text)
        {
            string search = text.Trim().ToLower();
            return FindAll(client => client.FullName.ToLower().Contains(search));
        }

        // Клієнти з паспортом — тільки їм можна оформити продаж
        public List<Client> GetWithPassport()
        {
            return FindAll(client => client.HasPassport);
        }
    }
}