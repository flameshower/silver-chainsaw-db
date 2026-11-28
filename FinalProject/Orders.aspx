<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Orders.aspx.cs" Inherits="FinalProject.WebForm1" %>
<%@ Register assembly="DevExpress.Web.v26.1, Version=26.1.3.0, Culture=neutral, PublicKeyToken=b88d1754d700e49a" namespace="DevExpress.Web" tagprefix="dx" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Orders</h2>
    <asp:SqlDataSource ID="SqlDataSourceOrders" runat="server" ConnectionString="<%$ ConnectionStrings:CSC341_Project_dwade006ConnectionString %>" DeleteCommand="spOrdersDelete" DeleteCommandType="StoredProcedure" InsertCommand="spOrdersInsert" InsertCommandType="StoredProcedure" SelectCommand="spOrdersSelect" SelectCommandType="StoredProcedure" UpdateCommand="spOrdersUpdate" UpdateCommandType="StoredProcedure">
        <DeleteParameters>
            <asp:Parameter Name="OrderID" Type="Int32" />
        </DeleteParameters>
        <InsertParameters>
            <asp:Parameter Direction="InputOutput" Name="OrderID" Type="Int32" />
            <asp:Parameter DbType="Date" Name="OrderDate" />
            <asp:Parameter Name="CustomerID" Type="Int32" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="CustomerID" Type="Int32" />
            <asp:Parameter DbType="Date" Name="OrderDate" />
            <asp:Parameter Name="OrderID" Type="Int32" />
        </UpdateParameters>
</asp:SqlDataSource>
    <dx:ASPxGridView ID="ASPxGridView1" runat="server" AutoGenerateColumns="False" DataSourceID="SqlDataSourceOrders" KeyFieldName="OrderID">
<SettingsPopup>
<FilterControl AutoUpdatePosition="False"></FilterControl>
</SettingsPopup>
        <Columns>
            <dx:GridViewCommandColumn ButtonRenderMode="Button" ButtonType="Button" ShowDeleteButton="True" ShowEditButton="True" ShowNewButtonInHeader="True" VisibleIndex="0">
            </dx:GridViewCommandColumn>
            <dx:GridViewDataTextColumn FieldName="OrderID" ReadOnly="True" VisibleIndex="1" Visible="False">
                <EditFormSettings Visible="False" />
            </dx:GridViewDataTextColumn>
            <dx:GridViewDataDateColumn FieldName="OrderDate" VisibleIndex="2">
            </dx:GridViewDataDateColumn>
            <dx:GridViewDataTextColumn FieldName="CustomerID" VisibleIndex="3" Visible="False">
            </dx:GridViewDataTextColumn>
        </Columns>
</dx:ASPxGridView>
    </asp:Content>
