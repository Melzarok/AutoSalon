using System;
using System.Collections.Generic;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Collections
{
    // Загальна колекція для будь-яких сутностей (T — Car, Client, Sale...)
    public class EntityCollection<T> where T : EntityBase
    {
        // Сам список закритий: змінювати його можна лише через методи нижче
        private readonly List<T> items = new List<T>();

        // Подія: колекція змінилася (форма підписується й оновлює таблицю)
        public event EventHandler Changed;

        public int Count => items.Count;

        public void Add(T item)
        {
            if (item == null)
                throw new ArgumentNullException(nameof(item));
            if (item.Id != 0 && FindById(item.Id) != null)
                throw new InvalidOperationException("Запис з Id " + item.Id + " вже є в колекції.");

            items.Add(item);
            OnChanged();
        }

        public bool Remove(T item)
        {
            bool removed = items.Remove(item);
            if (removed)
                OnChanged();
            return removed;
        }

        public T FindById(int id)
        {
            foreach (T item in items)
            {
                if (item.Id == id)
                    return item;
            }
            return null;
        }

        // Тільки для читання: зовні не можна додати чи видалити елемент в обхід Add/Remove
        public IReadOnlyList<T> GetAll()
        {
            return items.AsReadOnly();
        }

        // Пошук за умовою — для нащадків (CarCollection, ClientCollection...)
        protected List<T> FindAll(Predicate<T> condition)
        {
            return items.FindAll(condition);
        }

        protected void OnChanged()
        {
            Changed?.Invoke(this, EventArgs.Empty);
        }
    }
}