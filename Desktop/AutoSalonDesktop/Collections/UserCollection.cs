using System.Collections.Generic;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Collections
{
    // Співробітники салону (менеджери, керівники, адміністратори)
    public class UserCollection : EntityCollection<User>
    {
        // Скільки співробітників кожної ролі — підсумок на вкладці «Співробітники»
        public List<User> FindByRole(UserRole role)
        {
            return FindAll(user => user.Role == role);
        }
    }
}
