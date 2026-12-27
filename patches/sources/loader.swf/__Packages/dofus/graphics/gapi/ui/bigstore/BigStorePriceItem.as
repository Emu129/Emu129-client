class dofus.graphics.gapi.ui.bigstore.BigStorePriceItem extends ank.gapi.core.UIBasicComponent
{
   var _btnBuy;
   var _ldrIcon;
   var _mcList;
   var _mcRow;
   var _nSelectedIndex;
   var _oLine;
   var addToQueue;
   static var PRICE_COUNT = 3;
   static var PRICE_BUTTON_PREFIX = "_btnPriceSet";
   function BigStorePriceItem()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function set row(mcRow)
   {
      this._mcRow = mcRow;
   }
   function get grid()
   {
      return this._mcList._parent._parent;
   }
   function setValue(bUsed, sSuggested, oLine)
   {
      this._oLine = oLine;
      delete this._nSelectedIndex;
      if(bUsed)
      {
         this._ldrIcon.contentParams = oLine.item.params;
         this._ldrIcon.contentPath = oLine.item.iconFile;
      }
      else
      {
         this._ldrIcon.contentPath = "";
      }
      var i = 1;
      while(i <= PRICE_COUNT)
      {
         this.showPrice(i,bUsed);
         i = i + 1;
      }
      this._btnBuy._visible = bUsed && this.grid.canBuy;
      this._btnBuy.enabled = this._nSelectedIndex != undefined;
   }
   function showPrice(nIndex, bUsed)
   {
      var btnPrice = this[PRICE_BUTTON_PREFIX + nIndex];
      var nPrice = this._oLine["priceSet" + nIndex];
      var bForSale = bUsed && !_global.isNaN(nPrice);
      btnPrice._visible = bUsed;
      this["_mcMySale" + nIndex]._visible = bForSale && this._oLine["isMySale" + nIndex] == true;
      if(!bUsed)
      {
         return undefined;
      }
      var bSelected = bForSale && this.grid.isSelected(this._oLine.id,nIndex);
      btnPrice.enabled = bForSale;
      btnPrice.selected = bSelected;
      btnPrice.label = !bForSale ? "-  " : dofus.graphics.gapi.ui.bigstore.BigStoreTexts.formatKamas(_global.API,nPrice) + "  ";
      if(bSelected)
      {
         this._nSelectedIndex = nIndex;
         this.grid.setButtons(btnPrice,this._btnBuy);
      }
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.setValue(false);
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
   }
   function addListeners()
   {
      var i = 1;
      while(i <= PRICE_COUNT)
      {
         this[PRICE_BUTTON_PREFIX + i].addEventListener("click",this);
         i = i + 1;
      }
      this._btnBuy.addEventListener("click",this);
   }
   function initTexts()
   {
      this._btnBuy.label = _global.API.lang.getText("BUY");
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnBuy)
      {
         this.grid.window.askBuy(this._oLine.item,this._nSelectedIndex,this._oLine["priceSet" + this._nSelectedIndex]);
         return undefined;
      }
      var nIndex = Number(oEvent.target._name.substr(PRICE_BUTTON_PREFIX.length));
      if(!oEvent.target.selected)
      {
         delete this._nSelectedIndex;
         this.grid.clearSelection();
         this._btnBuy.enabled = false;
         return undefined;
      }
      this._nSelectedIndex = nIndex;
      this.grid.selectPrice(this._oLine,nIndex,oEvent.target,this._btnBuy);
      this._btnBuy.enabled = true;
      this._mcRow.select();
   }
}
