using System.Collections.Generic;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Collections
{
    public class UserCollection : EntityCollection<User>
    {
        public List<User> FindByRole(UserRole role)
        {
            return FindAll(user => user.Role == role);
        }
    }
}
