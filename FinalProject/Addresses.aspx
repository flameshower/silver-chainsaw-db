<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Addresses.aspx.cs" Inherits="FinalProject.Addresses" %>
<%@ Register assembly="DevExpress.Web.v26.1, Version=26.1.3.0, Culture=neutral, PublicKeyToken=b88d1754d700e49a" namespace="DevExpress.Web" tagprefix="dx" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Addresses</h2>
<asp:SqlDataSource ID="SqlDataSourceAddresses" runat="server" 
    ConnectionString="Data Source=lfdb01;Initial Catalog=CSC341_Project_dwade006;Integrated Security=True;TrustServerCertificate=True" 
    DeleteCommand="spAddressDelete" DeleteCommandType="StoredProcedure" 
    InsertCommand="spAddressInsert" InsertCommandType="StoredProcedure" 
    ProviderName="System.Data.SqlClient" 
    SelectCommand="spAddressSelect" SelectCommandType="StoredProcedure" 
    UpdateCommand="spAddressUpdate" UpdateCommandType="StoredProcedure">
    <DeleteParameters>
        <asp:Parameter Name="AddressID" Type="Int32" />
    </DeleteParameters>
    <InsertParameters>
        <asp:Parameter Direction="InputOutput" Name="AddressID" Type="Int32" />
        <asp:Parameter Name="CustomerID" Type="Int32" />
        <asp:Parameter Name="AddressLine1" Type="String" />
        <asp:Parameter Name="AddressLine2" Type="String" />
        <asp:Parameter Name="Town" Type="String" />
        <asp:Parameter Name="State" Type="String" />
        <asp:Parameter Name="PostalCode" Type="String" />
        <asp:Parameter Name="Country" Type="String" />
    </InsertParameters>
    <UpdateParameters>
        <asp:Parameter Name="AddressID" Type="Int32" />
        <asp:Parameter Name="CustomerID" Type="Int32" />
        <asp:Parameter Name="AddressLine1" Type="String" />
        <asp:Parameter Name="AddressLine2" Type="String" />
        <asp:Parameter Name="Town" Type="String" />
        <asp:Parameter Name="State" Type="String" />
        <asp:Parameter Name="PostalCode" Type="String" />
        <asp:Parameter Name="Country" Type="String" />
    </UpdateParameters>
</asp:SqlDataSource>
    Grid
<dx:ASPxGridView ID="ASPxGridView1" runat="server" DataSourceID="SqlDataSourceAddresses" Theme="Default" AutoGenerateColumns="False">
<SettingsPopup>
<FilterControl AutoUpdatePosition="False"></FilterControl>
</SettingsPopup>
    <Columns>
        <dx:GridViewCommandColumn ButtonRenderMode="Button" ButtonType="Button" ShowDeleteButton="True" ShowEditButton="True" ShowNewButtonInHeader="True" VisibleIndex="0">
        </dx:GridViewCommandColumn>
        <dx:GridViewDataTextColumn FieldName="AddressID" ReadOnly="True" Visible="False" VisibleIndex="1">
            <EditFormSettings Visible="False" />
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="CustomerID" Visible="False" VisibleIndex="2">
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="AddressLine1" VisibleIndex="3">
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="AddressLine2" VisibleIndex="4">
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="Town" VisibleIndex="5">
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="StateName" VisibleIndex="6">
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="PostalCode" VisibleIndex="7">
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="Country" VisibleIndex="8">
        </dx:GridViewDataTextColumn>
    </Columns>
</dx:ASPxGridView>
</asp:Content>
