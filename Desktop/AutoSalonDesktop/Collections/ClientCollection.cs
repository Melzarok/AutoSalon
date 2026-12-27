using System.Collections.Generic;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Collections
{
    public class ClientCollection : EntityCollection<Client>
    {
        public List<Client> FindByName(string text)
        {
            string search = text.Trim().ToLower();
            return FindAll(client => client.FullName.ToLower().Contains(search));
        }

        // без паспорта продаж не оформити
        public List<Client> GetWithPassport()
        {
            return FindAll(client => client.HasPassport);
        }
    }
}