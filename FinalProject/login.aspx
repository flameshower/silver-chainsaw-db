<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="login.aspx.cs" Inherits="FinalProject.login" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
        <div>
        <h2>Login</h2>
        
        <label>Username:</label>
        <asp:TextBox ID="txtUsername" runat="server"></asp:TextBox>
        <br /><br />
        
        <label>Password:</label>
        <asp:TextBox ID="txtPassword" TextMode="Password" runat="server"></asp:TextBox>
        <br /><br />
        
        <asp:CheckBox ID="chkRememberMe" runat="server" Text="Remember Me" />
        <br /><br />
        
        <asp:Button ID="btnSubmit" runat="server" Text="Log In" OnClick="btnSubmit_Click" />
        <br /><br />
        
        <asp:Label ID="lblMessage" runat="server" ForeColor="Red" Visible="false"></asp:Label>
    </div>
</asp:Content>
