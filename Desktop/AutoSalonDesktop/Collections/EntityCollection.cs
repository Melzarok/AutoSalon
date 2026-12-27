using System;
using System.Collections.Generic;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Collections
{
    public class EntityCollection<T> where T : EntityBase
    {
        private readonly List<T> items = new List<T>();

        // на неї підписуються форми, щоб оновити таблицю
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

        // щоб список не міняли в обхід Add і Remove
        public IReadOnlyList<T> GetAll()
        {
            return items.AsReadOnly();
        }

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