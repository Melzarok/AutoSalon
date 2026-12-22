using System.Collections.Generic;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Collections
{
    public class CarCollection : EntityCollection<Car>
    {
        public List<Car> FindByBrand(string brand)
        {
            return FindAll(car => car.Brand == brand);
        }

        public List<Car> FindByModel(string brand, string model)
        {
            return FindAll(car => car.Brand == brand && car.Model == model);
        }

        // Авто, які можна продати (у наявності)
        public List<Car> GetAvailable()
        {
            return FindAll(car => car.CanBeSold);
        }

        // Список марок без повторів, за алфавітом — для першого рівня TreeView
        public List<string> GetBrands()
        {
            List<string> brands = new List<string>();
            foreach (Car car in GetAll())
            {
                if (!brands.Contains(car.Brand))
                    brands.Add(car.Brand);
            }
            brands.Sort();
            return brands;
        }

        // Моделі однієї марки — для другого рівня TreeView
        public List<string> GetModels(string brand)
        {
            List<string> models = new List<string>();
            foreach (Car car in FindByBrand(brand))
            {
                if (!models.Contains(car.Model))
                    models.Add(car.Model);
            }
            models.Sort();
            return models;
        }
    }
}