// Objets choisis dans la liste de ce qu'un joueur vend, à l'hôtel de vente comme en boutique : le bouton « Retirer »
// en donne le nombre et les reprend tous d'un coup (Dofus Retro, EMU129-142).
class dofus.graphics.gapi.ui.bigstore.StockSelection
{
   var _btnRemove;
   var _livStock;
   var _oApi;
   var _sLabel;
   function StockSelection(oApi, livStock, btnRemove)
   {
      this._oApi = oApi;
      this._livStock = livStock;
      this._btnRemove = btnRemove;
      this._sLabel = oApi.lang.getText("REMOVE");
      livStock.list.multipleSelection = true;
      livStock.addEventListener("selectedItem",this);
      livStock.addEventListener("rollOverItem",this);
      this.refresh();
   }
   function getItems()
   {
      return this._livStock.list.getSelectedItems();
   }
   function refresh()
   {
      var nCount = this.getItems().length;
      this._btnRemove.enabled = nCount > 0;
      this._btnRemove.label = nCount <= 1 ? this._sLabel : this._sLabel + " (" + nCount + ")";
   }
   function clear()
   {
      this._livStock.list.selectedIndex = -1;
      this.refresh();
   }
   function remove()
   {
      this._oApi.network.Exchange.moveWholeItems(this.getItems(),false);
      this.clear();
   }
   function selectedItem(oEvent)
   {
      this.refresh();
   }
   function rollOverItem(oEvent)
   {
      this.refresh();
   }
}
