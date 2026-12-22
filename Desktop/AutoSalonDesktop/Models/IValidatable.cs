namespace AutoSalonDesktop.Models
{
    // Об'єкт уміє перевірити свої дані перед збереженням у базу
    public interface IValidatable
    {
        bool Validate(out string error);
    }
}