using System;
using System.Collections.Generic;
using System.Drawing;
using System.Windows.Forms;
using AutoSalonDesktop.Collections;
using AutoSalonDesktop.Data;
using AutoSalonDesktop.Models;

namespace AutoSalonDesktop.Forms
{
    // Головне вікно: вкладки Автомобілі / Клієнти / Продажі, доступ за роллю
    public class MainForm : Form
    {
        private readonly User currentUser;
        private readonly CarRepository carRepository;
        private readonly ClientRepository clientRepository;
        private readonly SaleRepository saleRepository;
        private readonly ReportRepository reportRepository;
        private readonly UserRepository userRepository;

        private CarCollection cars;
        private ClientCollection clients;
        private SaleCollection sales;
        private UserCollection staff;

        private TreeView treeCars;
        private ListView listCars;
        private ListView listClients;
        private TextBox txtClientSearch;
        private ListView listSales;
        private Label lblSalesTotal;
        private ListView listStaff;
        private Label lblStaffInfo;
        private ToolStripStatusLabel statusLabel;

        // true — користувач натиснув «Змінити користувача»; Program знову покаже вікно входу
        public bool LogoutRequested { get; private set; }

        public MainForm(User currentUser, Database database)
        {
            this.currentUser = currentUser;
            carRepository = new CarRepository(database);
            clientRepository = new ClientRepository(database);
            saleRepository = new SaleRepository(database);
            reportRepository = new ReportRepository(database);
            userRepository = new UserRepository(database);

            BuildInterface();
            LoadData();
        }

        // ---------- Побудова інтерфейсу ----------

        private void BuildInterface()
        {
            Text = "AutoSalon — " + currentUser.DisplayName;
            Font = new Font("Segoe UI", 10);
            StartPosition = FormStartPosition.CenterScreen;
            Size = new Size(1150, 650);
            MinimumSize = new Size(800, 500);

            TabControl tabs = new TabControl { Dock = DockStyle.Fill };
            tabs.TabPages.Add(BuildCarsTab());
            tabs.TabPages.Add(BuildClientsTab());
            tabs.TabPages.Add(BuildSalesTab());
            if (currentUser.CanManageUsers)
                tabs.TabPages.Add(BuildStaffTab());   // вкладка лише для адміністратора

            MenuStrip menu = new MenuStrip();
            ToolStripMenuItem fileMenu = new ToolStripMenuItem("Файл");
            ToolStripMenuItem refreshItem = new ToolStripMenuItem("Оновити дані", null, RefreshItem_Click);
            refreshItem.ShortcutKeys = Keys.F5;
            ToolStripMenuItem logoutItem = new ToolStripMenuItem("Змінити користувача", null, LogoutItem_Click);
            ToolStripMenuItem exitItem = new ToolStripMenuItem("Вихід", null, ExitItem_Click);
            fileMenu.DropDownItems.Add(refreshItem);
            fileMenu.DropDownItems.Add(logoutItem);
            fileMenu.DropDownItems.Add(new ToolStripSeparator());
            fileMenu.DropDownItems.Add(exitItem);
            menu.Items.Add(fileMenu);

            // Пункт «Звіти» — лише для керівника та адміністратора
            if (currentUser.CanViewReports)
                menu.Items.Add(new ToolStripMenuItem("Звіти", null, ReportsItem_Click));
            MainMenuStrip = menu;

            StatusStrip status = new StatusStrip();
            statusLabel = new ToolStripStatusLabel();
            status.Items.Add(statusLabel);

            // Елемент з Dock = Fill додається першим, інакше меню і рядок стану його перекриють
            Controls.Add(tabs);
            Controls.Add(menu);
            Controls.Add(status);
        }

        private TabPage BuildCarsTab()
        {
            TabPage page = new TabPage("Автомобілі");

            treeCars = new TreeView { Dock = DockStyle.Left, Width = 300, HideSelection = false };
            treeCars.AfterSelect += TreeCars_AfterSelect;

            listCars = CreateListView(
                new[] { "№", "Марка і модель", "Колір", "Країна", "Рік", "Ціна", "Стан", "Пробіг, км", "Статус" },
                new[] { 45, 190, 100, 100, 60, 110, 100, 100, 180 });

            page.Controls.Add(listCars);
            page.Controls.Add(treeCars);
            return page;
        }

        private TabPage BuildClientsTab()
        {
            TabPage page = new TabPage("Клієнти");

            Panel top = new Panel { Dock = DockStyle.Top, Height = 42 };
            Label lblSearch = new Label { Text = "Пошук за ПІБ:", Location = new Point(6, 12), AutoSize = true };
            txtClientSearch = new TextBox { Location = new Point(120, 9), Width = 250 };
            txtClientSearch.TextChanged += TxtClientSearch_TextChanged;
            top.Controls.Add(lblSearch);
            top.Controls.Add(txtClientSearch);

            // Кнопки бачать лише ті, кому дозволено змінювати клієнтів
            if (currentUser.CanEditClients)
            {
                Button btnAdd = new Button { Text = "Додати", Location = new Point(390, 7), Size = new Size(100, 28) };
                btnAdd.Click += BtnAddClient_Click;
                Button btnEdit = new Button { Text = "Змінити", Location = new Point(500, 7), Size = new Size(100, 28) };
                btnEdit.Click += BtnEditClient_Click;
                Button btnDelete = new Button { Text = "Видалити", Location = new Point(610, 7), Size = new Size(100, 28) };
                btnDelete.Click += BtnDeleteClient_Click;
                top.Controls.AddRange(new Control[] { btnAdd, btnEdit, btnDelete });
            }

            listClients = CreateListView(
                new[] { "ПІБ", "Телефон", "Email", "Паспорт", "Покупок", "Адреса" },
                new[] { 260, 140, 230, 110, 80, 320 });
            if (currentUser.CanEditClients)
                listClients.DoubleClick += BtnEditClient_Click;   // подвійний клік = «Змінити»

            page.Controls.Add(listClients);
            page.Controls.Add(top);
            return page;
        }

        private TabPage BuildSalesTab()
        {
            TabPage page = new TabPage(currentUser.Role == UserRole.Manager ? "Мої продажі" : "Продажі");

            listSales = CreateListView(
                new[] { "Дата", "Автомобіль", "Клієнт", "Менеджер", "Оплата", "Доставка", "Ціна" },
                new[] { 100, 220, 220, 110, 220, 90, 120 });

            lblSalesTotal = new Label
            {
                Dock = DockStyle.Bottom,
                Height = 30,
                TextAlign = ContentAlignment.MiddleRight,
                Font = new Font("Segoe UI", 10, FontStyle.Bold)
            };

            page.Controls.Add(listSales);
            page.Controls.Add(lblSalesTotal);

            // Оформлювати продажі можуть лише менеджер і адміністратор
            if (currentUser.CanSell)
            {
                Panel top = new Panel { Dock = DockStyle.Top, Height = 42 };
                Button btnNewSale = new Button { Text = "Оформити продаж", Location = new Point(6, 7), Size = new Size(160, 28) };
                btnNewSale.Click += BtnNewSale_Click;
                top.Controls.Add(btnNewSale);
                page.Controls.Add(top);
            }
            return page;
        }

        private TabPage BuildStaffTab()
        {
            TabPage page = new TabPage("Співробітники");

            Panel top = new Panel { Dock = DockStyle.Top, Height = 42 };
            Button btnAddStaff = new Button { Text = "Додати співробітника", Location = new Point(6, 7), Size = new Size(190, 28) };
            btnAddStaff.Click += BtnAddStaff_Click;
            Button btnToggle = new Button { Text = "Заблокувати / Розблокувати", Location = new Point(206, 7), Size = new Size(230, 28) };
            btnToggle.Click += BtnToggleStaff_Click;
            Button btnDeleteStaff = new Button { Text = "Видалити", Location = new Point(446, 7), Size = new Size(100, 28) };
            btnDeleteStaff.Click += BtnDeleteStaff_Click;
            lblStaffInfo = new Label { Location = new Point(560, 12), AutoSize = true };
            top.Controls.AddRange(new Control[] { btnAddStaff, btnToggle, btnDeleteStaff, lblStaffInfo });

            listStaff = CreateListView(
                new[] { "№", "Логін", "Роль", "Статус", "Продажів" },
                new[] { 50, 220, 160, 130, 100 });

            page.Controls.Add(listStaff);
            page.Controls.Add(top);
            return page;
        }

        // Однакові налаштування для всіх таблиць
        private ListView CreateListView(string[] columns, int[] widths)
        {
            ListView list = new ListView
            {
                Dock = DockStyle.Fill,
                View = View.Details,
                FullRowSelect = true,
                GridLines = true,
                MultiSelect = false,
                HideSelection = false
            };
            for (int i = 0; i < columns.Length; i++)
                list.Columns.Add(columns[i], widths[i]);
            return list;
        }

        // ---------- Завантаження і показ даних ----------

        private void LoadData()
        {
            try
            {
                cars = carRepository.LoadAll();
                clients = clientRepository.LoadAll();
                sales = saleRepository.LoadAll();
                staff = currentUser.CanManageUsers ? userRepository.GetStaff() : null;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не вдалося завантажити дані:\n" + ex.Message,
                                "AutoSalon", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            // Підписка на подію колекції: змінився список клієнтів — перемальовуємо таблицю
            clients.Changed += Clients_Changed;

            FillCarTree();
            FillClients();
            FillSales();
            if (staff != null)
            {
                staff.Changed += Staff_Changed;
                FillStaff();
            }
            UpdateStatus();
        }

        // Дерево: Марка -> Модель -> конкретні авто
        private void FillCarTree()
        {
            treeCars.BeginUpdate();
            treeCars.Nodes.Clear();
            foreach (string brand in cars.GetBrands())
            {
                TreeNode brandNode = treeCars.Nodes.Add(brand);
                foreach (string model in cars.GetModels(brand))
                {
                    TreeNode modelNode = brandNode.Nodes.Add(model);
                    foreach (Car car in cars.FindByModel(brand, model))
                    {
                        TreeNode carNode = modelNode.Nodes.Add(car.Color + ", " + car.Year + " — " + car.StatusText);
                        carNode.Tag = car;   // у вузлі зберігаємо сам об'єкт
                        if (car.Status == CarStatus.Sold)
                            carNode.ForeColor = Color.Gray;
                    }
                }
            }
            treeCars.EndUpdate();
            listCars.Items.Clear();
        }

        private void FillCarList(List<Car> list)
        {
            listCars.BeginUpdate();
            listCars.Items.Clear();
            foreach (Car car in list)
            {
                ListViewItem item = new ListViewItem(car.Id.ToString());
                item.SubItems.Add(car.Brand + " " + car.Model);
                item.SubItems.Add(car.Color);
                item.SubItems.Add(car.Country);
                item.SubItems.Add(car.Year.ToString());
                item.SubItems.Add(car.Price.ToString("N2"));
                item.SubItems.Add(car.ConditionText);
                item.SubItems.Add(car.Mileage.ToString("N0"));
                item.SubItems.Add(car.StatusText);
                item.Tag = car;
                if (car.Status == CarStatus.Sold)
                    item.ForeColor = Color.Gray;
                listCars.Items.Add(item);
            }
            listCars.EndUpdate();
        }

        private void FillClients()
        {
            if (clients == null)
                return;

            listClients.BeginUpdate();
            listClients.Items.Clear();
            foreach (Client client in clients.FindByName(txtClientSearch.Text))
            {
                ListViewItem item = new ListViewItem(client.FullName);
                item.SubItems.Add(client.Phone);
                item.SubItems.Add(client.Email);
                item.SubItems.Add(client.HasPassport ? client.PassportSeries + " " + client.PassportNumber : "—");
                item.SubItems.Add(sales.FindByClient(client.Id).Count.ToString());
                item.SubItems.Add(client.Address ?? "");
                item.Tag = client;
                listClients.Items.Add(item);
            }
            listClients.EndUpdate();
        }

        private void FillSales()
        {
            // Менеджер бачить лише свої продажі, керівник і адміністратор — усі
            List<Sale> list = currentUser.Role == UserRole.Manager
                ? sales.FindByManager(currentUser.Id)
                : new List<Sale>(sales.GetAll());

            decimal total = 0;
            listSales.BeginUpdate();
            listSales.Items.Clear();
            foreach (Sale sale in list)
            {
                ListViewItem item = new ListViewItem(sale.Date.ToShortDateString());
                item.SubItems.Add(sale.CarName);
                item.SubItems.Add(sale.ClientName);
                item.SubItems.Add(sale.ManagerLogin);
                item.SubItems.Add(sale.MethodText + ", " + sale.TypeText);
                item.SubItems.Add(sale.Delivery ? "Так" : "Ні");
                item.SubItems.Add(sale.Price.ToString("N2"));
                item.Tag = sale;
                listSales.Items.Add(item);
                total += sale.Price;
            }
            listSales.EndUpdate();
            lblSalesTotal.Text = "Продажів: " + list.Count + "    Сума: " + total.ToString("N2") + "  ";
        }

        private void FillStaff()
        {
            listStaff.BeginUpdate();
            listStaff.Items.Clear();
            foreach (User user in staff.GetAll())
            {
                ListViewItem item = new ListViewItem(user.Id.ToString());
                item.SubItems.Add(user.Login);
                item.SubItems.Add(user.RoleText);
                item.SubItems.Add(user.StatusText);
                item.SubItems.Add(user.CanSell ? sales.FindByManager(user.Id).Count.ToString() : "—");
                item.Tag = user;
                if (!user.IsActive)
                    item.ForeColor = Color.Gray;
                listStaff.Items.Add(item);
            }
            listStaff.EndUpdate();

            lblStaffInfo.Text = string.Format("Менеджерів: {0}   Керівників: {1}   Адміністраторів: {2}",
                staff.FindByRole(UserRole.Manager).Count,
                staff.FindByRole(UserRole.Director).Count,
                staff.FindByRole(UserRole.Admin).Count);
        }

        private void UpdateStatus()
        {
            statusLabel.Text = string.Format(
                "Авто: {0} (у наявності: {1})   |   Клієнтів: {2}   |   Продажів: {3}",
                cars.Count, cars.GetAvailable().Count, clients.Count, sales.Count);
        }

        // Обраний у списку клієнт або null
        private Client SelectedClient()
        {
            if (listClients.SelectedItems.Count == 0)
            {
                MessageBox.Show("Оберіть клієнта у списку.", "AutoSalon");
                return null;
            }
            return (Client)listClients.SelectedItems[0].Tag;
        }

        // ---------- Обробники подій ----------

        private void TreeCars_AfterSelect(object sender, TreeViewEventArgs e)
        {
            List<Car> selected;
            if (e.Node.Level == 0)            // марка
                selected = cars.FindByBrand(e.Node.Text);
            else if (e.Node.Level == 1)       // модель
                selected = cars.FindByModel(e.Node.Parent.Text, e.Node.Text);
            else                              // конкретне авто
                selected = new List<Car> { (Car)e.Node.Tag };

            FillCarList(selected);
        }

        private void TxtClientSearch_TextChanged(object sender, EventArgs e)
        {
            FillClients();
        }

        private void Clients_Changed(object sender, EventArgs e)
        {
            FillClients();
            UpdateStatus();
        }

        private void BtnAddClient_Click(object sender, EventArgs e)
        {
            using (ClientForm form = new ClientForm(clientRepository, null))
            {
                if (form.ShowDialog(this) == DialogResult.OK)
                    clients.Add(form.Result);   // колекція викличе Changed -> таблиця оновиться
            }
        }

        private void BtnEditClient_Click(object sender, EventArgs e)
        {
            Client client = SelectedClient();
            if (client == null)
                return;

            using (ClientForm form = new ClientForm(clientRepository, client))
            {
                if (form.ShowDialog(this) == DialogResult.OK)
                {
                    // Замінюємо старий об'єкт новим, з тим самим Id
                    clients.Remove(client);
                    clients.Add(form.Result);
                }
            }
        }

        private void BtnDeleteClient_Click(object sender, EventArgs e)
        {
            Client client = SelectedClient();
            if (client == null)
                return;

            if (MessageBox.Show("Видалити клієнта " + client.FullName + "?", "Підтвердження",
                    MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes)
                return;

            try
            {
                if (clientRepository.Delete(client, out string error))
                    clients.Remove(client);
                else
                    MessageBox.Show(error, "AutoSalon", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Помилка бази даних: " + ex.Message, "AutoSalon",
                                MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void BtnNewSale_Click(object sender, EventArgs e)
        {
            using (SaleForm form = new SaleForm(saleRepository, currentUser, cars, clients))
            {
                if (form.ShowDialog(this) == DialogResult.OK)
                {
                    // Тригер у базі змінив статус авто на 'sold' — перечитуємо все з бази
                    LoadData();
                    MessageBox.Show("Продаж оформлено.", "AutoSalon",
                                    MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
            }
        }

        private void Staff_Changed(object sender, EventArgs e)
        {
            FillStaff();
        }

        private void BtnAddStaff_Click(object sender, EventArgs e)
        {
            using (StaffForm form = new StaffForm(userRepository))
            {
                if (form.ShowDialog(this) == DialogResult.OK)
                    staff.Add(form.Result);   // колекція викличе Changed -> таблиця оновиться
            }
        }

        // Обраний співробітник або null. Власний обліковий запис змінювати не можна,
        // інакше адміністратор може заблокувати сам себе і ніхто не зможе керувати акаунтами
        private User SelectedStaff()
        {
            if (listStaff.SelectedItems.Count == 0)
            {
                MessageBox.Show("Оберіть співробітника у списку.", "AutoSalon");
                return null;
            }
            User user = (User)listStaff.SelectedItems[0].Tag;
            if (user.Id == currentUser.Id)
            {
                MessageBox.Show("Не можна змінювати власний обліковий запис.", "AutoSalon");
                return null;
            }
            return user;
        }

        private void BtnToggleStaff_Click(object sender, EventArgs e)
        {
            User user = SelectedStaff();
            if (user == null)
                return;

            bool newActive = !user.IsActive;
            string action = newActive ? "Розблокувати" : "Заблокувати";
            if (MessageBox.Show(action + " обліковий запис " + user.Login + "?", "Підтвердження",
                    MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes)
                return;

            try
            {
                userRepository.SetActive(user, newActive);
                // Замінюємо об'єкт новим з іншим статусом -> подія Changed оновить таблицю
                staff.Remove(user);
                staff.Add(new User(user.Id, user.Login, user.Role, newActive));
            }
            catch (Exception ex)
            {
                MessageBox.Show("Помилка бази даних: " + ex.Message, "AutoSalon",
                                MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void BtnDeleteStaff_Click(object sender, EventArgs e)
        {
            User user = SelectedStaff();
            if (user == null)
                return;

            if (MessageBox.Show("Видалити обліковий запис " + user.Login + " повністю?", "Підтвердження",
                    MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes)
                return;

            try
            {
                if (userRepository.Delete(user, out string error))
                    staff.Remove(user);
                else
                    MessageBox.Show(error, "AutoSalon", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Помилка бази даних: " + ex.Message, "AutoSalon",
                                MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void ReportsItem_Click(object sender, EventArgs e)
        {
            using (ReportForm form = new ReportForm(reportRepository))
            {
                form.ShowDialog(this);
            }
        }

        private void RefreshItem_Click(object sender, EventArgs e)
        {
            LoadData();
        }

        private void ExitItem_Click(object sender, EventArgs e)
        {
            Close();
        }

        private void LogoutItem_Click(object sender, EventArgs e)
        {
            LogoutRequested = true;
            Close();
        }
    }
}