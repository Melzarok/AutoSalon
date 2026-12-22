using System;

namespace AutoSalonDesktop.Models
{
    // Абстрактний базовий клас: у кожної сутності є Id і назва для показу у списках
    public abstract class EntityBase
    {
        public int Id { get; private set; }

        protected EntityBase(int id)
        {
            Id = id;
        }

        // Кожен нащадок сам визначає, як він виглядає у списку
        public abstract string DisplayName { get; }

        // Id нового запису стає відомим лише після INSERT у базу
        public void AssignId(int id)
        {
            if (Id != 0)
                throw new InvalidOperationException("Id вже призначено.");
            Id = id;
        }

        public override string ToString()
        {
            return DisplayName;
        }
    }
}