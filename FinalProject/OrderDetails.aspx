<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="OrderDetails.aspx.cs" Inherits="FinalProject.OrderDetails" %>
<%@ Register assembly="DevExpress.Web.v26.1, Version=26.1.3.0, Culture=neutral, PublicKeyToken=b88d1754d700e49a" namespace="DevExpress.Web" tagprefix="dx" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Order Details</h2>
    <asp:SqlDataSource ID="SqlDataSourceOrderDetails" runat="server" ConnectionString="<%$ ConnectionStrings:CSC341_Project_dwade006ConnectionString2 %>" DeleteCommand="spOrderDetailsDelete" DeleteCommandType="StoredProcedure" InsertCommand="spOrderDetailsInsert" InsertCommandType="StoredProcedure" ProviderName="<%$ ConnectionStrings:CSC341_Project_dwade006ConnectionString2.ProviderName %>" SelectCommand="spOrderDetailsSelect" SelectCommandType="StoredProcedure" UpdateCommand="spOrderDetailsUpdate" UpdateCommandType="StoredProcedure">
        <DeleteParameters>
            <asp:Parameter Name="DetailID" Type="Int32" />
        </DeleteParameters>
        <InsertParameters>
            <asp:Parameter Direction="InputOutput" Name="DetailID" Type="Int32" />
            <asp:Parameter Name="OrderID" Type="Int32" />
            <asp:Parameter Name="ProductID" Type="Int32" />
            <asp:Parameter Name="Quantity" Type="Int32" />
            <asp:Parameter Name="TotalCost" Type="Decimal" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="DetailID" Type="Int32" />
            <asp:Parameter Name="OrderID" Type="Int32" />
            <asp:Parameter Name="ProductID" Type="Int32" />
            <asp:Parameter Name="Quantity" Type="Int32" />
            <asp:Parameter Name="TotalCost" Type="Decimal" />
        </UpdateParameters>
    </asp:SqlDataSource>
<dx:ASPxGridView ID="ASPxGridView1" runat="server" AutoGenerateColumns="False" DataSourceID="SqlDataSourceOrderDetails" KeyFieldName="DetailID">
<SettingsPopup>
<FilterControl AutoUpdatePosition="False"></FilterControl>
</SettingsPopup>
    <Columns>
        <dx:GridViewCommandColumn ButtonRenderMode="Button" ButtonType="Button" ShowDeleteButton="True" ShowEditButton="True" ShowNewButtonInHeader="True" VisibleIndex="0">
        </dx:GridViewCommandColumn>
        <dx:GridViewDataTextColumn FieldName="DetailID" ReadOnly="True" VisibleIndex="1" Visible="False">
            <EditFormSettings Visible="False" />
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="OrderID" VisibleIndex="2" Visible="False">
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="Quantity" VisibleIndex="4">
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataTextColumn FieldName="TotalCost" VisibleIndex="5">
        </dx:GridViewDataTextColumn>
        <dx:GridViewDataComboBoxColumn FieldName="ProductID" Visible="False" VisibleIndex="3">
            <PropertiesComboBox DataSourceID="SqlDataSourceOrderDetails" ValueField="ProductID" ValueType="System.Int32">
            </PropertiesComboBox>
        </dx:GridViewDataComboBoxColumn>
    </Columns>
</dx:ASPxGridView>
</asp:Content>
