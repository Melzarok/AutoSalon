using System;

namespace AutoSalonDesktop.Models
{
    public abstract class EntityBase
    {
        public int Id { get; private set; }

        protected EntityBase(int id)
        {
            Id = id;
        }

        public abstract string DisplayName { get; }

        // id відомий тільки після INSERT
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