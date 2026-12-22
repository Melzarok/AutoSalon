using System.Collections.Generic;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Collections
{
    public class SaleCollection : EntityCollection<Sale>
    {
        // Продажі одного менеджера — вкладка «Мої продажі» і кількість у «Співробітниках»
        public List<Sale> FindByManager(int managerId)
        {
            return FindAll(sale => sale.ManagerId == managerId);
        }

        // Покупки одного клієнта — для колонки «Покупок» у списку клієнтів
        public List<Sale> FindByClient(int clientId)
        {
            return FindAll(sale => sale.ClientId == clientId);
        }
    }
}
