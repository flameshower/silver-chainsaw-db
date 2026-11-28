using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.Security;
using System.Web.UI.WebControls;

namespace FinalProject
{
    public partial class login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Optional: Redirect authenticated users away from the login page
            if (User.Identity.IsAuthenticated)
            {
                Response.Redirect("~/Orders.aspx");
            }
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text; // Handle securely

            // 1. Validate your user credentials against SQL Server database
            if (ValidateUser(username, password))
            {
                // 2. Clear any lingering session states
                Session.Clear();

                // 3. Issue the persistent or session-based authentication cookie
                bool isPersistent = chkRememberMe.Checked;

                // Automatically issues cookie and redirects to the original requested CRUD page (or default URL)
                FormsAuthentication.RedirectFromLoginPage(username, isPersistent);
            }
            else
            {
                // Display error to the user
                lblMessage.Text = "Invalid username or password.";
                lblMessage.Visible = true;
            }
        }

        private bool ValidateUser(string username, string password)
        {
            // TODO: Implement your database lookup logic here
            // Ensure you use parameterized queries and hash comparisons (e.g., BCrypt or PBKDF2)

            return username.ToLower() == "admin" && password == "SecurePass123";
        }
    }
}