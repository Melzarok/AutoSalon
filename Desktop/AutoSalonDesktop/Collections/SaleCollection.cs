using System.Collections.Generic;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Collections
{
    public class SaleCollection : EntityCollection<Sale>
    {
        public List<Sale> FindByManager(int managerId)
        {
            return FindAll(sale => sale.ManagerId == managerId);
        }

        public List<Sale> FindByClient(int clientId)
        {
            return FindAll(sale => sale.ClientId == clientId);
        }
    }
}
