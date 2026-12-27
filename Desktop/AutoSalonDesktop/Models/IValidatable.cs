namespace AutoSalonDesktop.Models
{
    public interface IValidatable
    {
        bool Validate(out string error);
    }
}