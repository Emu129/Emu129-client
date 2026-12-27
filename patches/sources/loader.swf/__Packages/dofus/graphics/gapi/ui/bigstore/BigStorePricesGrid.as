// Grille des lots en vente d'un objet, comme dans Dofus Retro (EMU129-142), dans les fenêtres d'achat et de vente. La
// fenêtre donne _oData ; celle d'achat a en plus askBuy() et isSimilarToPreviousBought().
class dofus.graphics.gapi.ui.bigstore.BigStorePricesGrid extends ank.gapi.core.UIBasicComponent
{
   var _btnSelectedBuy;
   var _btnSelectedPrice;
   var _dgPrices;
   var _nSelectedIndex;
   var _nSelectedLineID;
   var _parent;
   var addToQueue;
   static var CLASS_NAME = "BigStorePricesGrid";
   function BigStorePricesGrid()
   {
      super();
   }
   function get hasSelection()
   {
      return this._nSelectedLineID != undefined;
   }
   function get canBuy()
   {
      return this._parent.askBuy != undefined;
   }
   function get window()
   {
      return this._parent;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.modelChanged2});
   }
   function addListeners()
   {
      this._dgPrices.addEventListener("itemSelected",this);
      this._parent._oData.addEventListener("modelChanged2",this);
   }
   function initTexts()
   {
      var oData = this._parent._oData;
      this._dgPrices.columnsNames = ["","x" + oData.quantity1,"x" + oData.quantity2,"x" + oData.quantity3];
   }
   // Demande les lots d'un objet ; sans objet, la grille se vide
   function showItem(oItem)
   {
      this._dgPrices.selectedIndex = -1;
      this._dgPrices.setVPosition(0);
      this.clearSelection();
      if(oItem == undefined)
      {
         this._dgPrices.dataProvider = new ank.utils.ExtendedArray();
         return undefined;
      }
      _global.API.network.Exchange.bigStoreItemList(oItem.unicID);
   }
   function clearSelection()
   {
      this._btnSelectedPrice.selected = false;
      this._btnSelectedBuy.enabled = false;
      delete this._nSelectedLineID;
      delete this._nSelectedIndex;
      delete this._btnSelectedPrice;
      delete this._btnSelectedBuy;
   }
   function isSelected(nLineID, nIndex)
   {
      return nLineID == this._nSelectedLineID && nIndex == this._nSelectedIndex;
   }
   // Boutons du lot choisi : ils changent quand la grille défile
   function setButtons(btnPrice, btnBuy)
   {
      if(this._btnSelectedPrice != btnPrice)
      {
         this._btnSelectedPrice.selected = false;
      }
      if(this._btnSelectedBuy != btnBuy)
      {
         this._btnSelectedBuy.enabled = false;
      }
      this._btnSelectedPrice = btnPrice;
      this._btnSelectedBuy = btnBuy;
   }
   function selectPrice(oLine, nIndex, btnPrice, btnBuy)
   {
      this._nSelectedLineID = oLine.id;
      this._nSelectedIndex = nIndex;
      this.setButtons(btnPrice,btnBuy);
   }
   function modelChanged2(oEvent)
   {
      this.clearSelection();
      var eaLines = this._parent._oData.inventory2;
      var i = 0;
      while(i < eaLines.length)
      {
         if(this._parent.isSimilarToPreviousBought(eaLines[i]))
         {
            this._nSelectedLineID = eaLines[i].id;
            this._nSelectedIndex = this._parent.previousBoughtIndex;
            break;
         }
         i = i + 1;
      }
      // Prévenue avant la liste : un lot racheté bien plus cher n'est plus choisi quand elle se redessine
      eaLines.addEventListener("modelChanged",this);
      this._dgPrices.dataProvider = eaLines;
   }
   function modelChanged(oEvent)
   {
      var oFound = this._parent._oData.inventory2.findFirstItem("id",this._nSelectedLineID);
      var bBought = this._nSelectedLineID == this._parent.previousBoughtID && this._nSelectedIndex == this._parent.previousBoughtIndex;
      if(oFound.index == -1 || bBought && !this._parent.isSimilarToPreviousBought(oFound.item))
      {
         this.clearSelection();
      }
   }
   function itemSelected(oEvent)
   {
      var oItem = oEvent.row.item.item;
      if(oItem == undefined)
      {
         return undefined;
      }
      if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
      {
         _global.API.kernel.GameManager.insertItemInChat(oItem);
         return undefined;
      }
      this._parent.showLineItem(oItem);
   }
}
