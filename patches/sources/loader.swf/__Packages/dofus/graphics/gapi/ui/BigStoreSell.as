// Vente dans un hôtel de vente, fenêtre de Dofus Retro (EMU129-142)
class dofus.graphics.gapi.ui.BigStoreSell extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnAdd;
   var _btnClose;
   var _btnFilterSell;
   var _btnRemove;
   var _btnSwitchToBuy;
   var _btnTypes;
   var _cbQuantity;
   var _itvItemViewer;
   var _lblFilterSell;
   var _lblKama;
   var _lblMiddlePrice;
   var _lblPrice;
   var _lblQuantity;
   var _lblQuantityValue;
   var _lblTaxTime;
   var _lblTaxTimeValue;
   var _livInventory;
   var _livInventory2;
   var _mcBuyArrow;
   var _mcKamaSymbol;
   var _mcMask;
   var _mcPrice;
   var _mcPricesGrid;
   var _mcSellArrow;
   var _nLastPrice;
   var _nLastQuantityIndex;
   var _oData;
   var _oSelectedItem;
   var _srBottom;
   var _ssStock;
   var _tiPrice;
   var _txtBadItem;
   var _winInventory;
   var _winInventory2;
   var _winItemViewer;
   var addToQueue;
   var api;
   var gapi;
   static var CLASS_NAME = "BigStoreSell";
   // Que montre la partie du milieu ?
   static var MODE_NONE = 0;
   static var MODE_ADD = 1;
   static var MODE_REMOVE = 2;
   static var MODE_BAD_ITEM = 3;
   static var QUANTITY_COUNT = 3;
   var _nMode = 0;
   function BigStoreSell()
   {
      super();
   }
   function set data(oData)
   {
      this._oData = oData;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      this.gapi.hideTooltip();
      this.api.network.Exchange.leave();
      return true;
   }
   function createChildren()
   {
      this.setMode(MODE_NONE);
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.initData});
   }
   function addListeners()
   {
      this._livInventory.addEventListener("selectedItem",this);
      this._livInventory2.addEventListener("selectedItem",this);
      this._btnAdd.addEventListener("click",this);
      this._btnRemove.addEventListener("click",this);
      this._btnClose.addEventListener("click",this);
      this._btnSwitchToBuy.addEventListener("click",this);
      this._btnTypes.addEventListener("over",this);
      this._btnTypes.addEventListener("out",this);
      this._btnFilterSell.addEventListener("click",this);
      this._btnFilterSell.addEventListener("over",this);
      this._btnFilterSell.addEventListener("out",this);
      this._lblKama.addEventListener("over",this);
      this._lblKama.addEventListener("out",this);
      this._lblKama.enableOverEvents = true;
      this._tiPrice.addEventListener("change",this);
      this._oData.addEventListener("modelChanged",this);
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
   }
   function initTexts()
   {
      this._btnAdd.label = this.api.lang.getText("PUT_ON_SELL");
      this._btnSwitchToBuy.label = this.api.lang.getText("BIGSTORE_MODE_BUY");
      this._lblQuantity.text = this.api.lang.getText("SET_QUANTITY") + " :";
      this._lblPrice.text = this.api.lang.getText("SET_PRICE") + " :";
      this._lblFilterSell.text = this.api.lang.getText("BIGSTORE_FILTER");
      this._winInventory.title = this.api.datacenter.Player.data.name;
   }
   function initData()
   {
      this._tiPrice.tabIndex = 0;
      this._ssStock = new dofus.graphics.gapi.ui.bigstore.StockSelection(this.api,this._livInventory2,this._btnRemove);
      this.enableFilter(this.api.kernel.OptionsManager.getOption("BigStoreSellFilter"));
      this._livInventory.dataProvider = this.api.datacenter.Player.Inventory;
      this._livInventory.kamasProvider = this.api.datacenter.Player;
      this.modelChanged();
   }
   function enableFilter(bEnable)
   {
      this._btnFilterSell.selected = bEnable;
      this._livInventory.customInventoryFilter = !bEnable ? undefined : new dofus.graphics.gapi.ui.bigstore.BigStoreSellFilter(Number(this._oData.maxLevel),this._oData.types);
   }
   function setMode(nMode)
   {
      this._nMode = nMode;
      var bItem = nMode != MODE_NONE;
      var bSale = nMode == MODE_ADD || nMode == MODE_REMOVE;
      var bAdd = nMode == MODE_ADD;
      var bRemove = nMode == MODE_REMOVE;
      this._itvItemViewer._visible = bItem;
      this._winItemViewer._visible = bItem;
      this._mcPricesGrid._visible = bSale;
      this._lblMiddlePrice._visible = bSale;
      this._srBottom._visible = bSale;
      this._lblTaxTime._visible = bSale;
      this._lblTaxTimeValue._visible = bSale;
      this._lblQuantity._visible = bSale;
      this._lblPrice._visible = bSale;
      this._tiPrice._visible = bSale;
      this._tiPrice.enabled = bAdd;
      this._mcPrice._visible = bAdd;
      this._mcKamaSymbol._visible = bAdd;
      this._cbQuantity._visible = bAdd;
      this._btnAdd._visible = bAdd;
      this._mcSellArrow._visible = bAdd;
      this._lblQuantityValue._visible = bRemove;
      this._mcBuyArrow._visible = bRemove;
      this._mcMask._visible = nMode == MODE_BAD_ITEM;
      this._txtBadItem._visible = nMode == MODE_BAD_ITEM;
      if(this._lblTaxTime.text != undefined)
      {
         this._lblTaxTime.text = this.api.lang.getText(!bRemove ? "BIGSTORE_TAX" : "BIGSTORE_TIME") + " :";
         this._lblTaxTimeValue.text = "";
      }
   }
   function clearItem()
   {
      this._oSelectedItem = undefined;
      this.setMode(MODE_NONE);
   }
   // Pourquoi l'objet ne peut-il pas être vendu ici ? Rien s'il le peut.
   function getRefusal(oItem)
   {
      if(!this._oData.typesObj[oItem.realType] || oItem.isAssociate)
      {
         return "BIGSTORE_BAD_TYPE";
      }
      if(oItem.level > this._oData.maxLevel)
      {
         return "BIGSTORE_BAD_LEVEL";
      }
      return oItem.canBeExchange ? undefined : "ITEM_LINKED_CANT_SELL";
   }
   // Tailles de lot possibles ; celle du dernier lot vendu reste choisie si elle l'est encore
   function showQuantities(nQuantity)
   {
      var eaQuantities = new ank.utils.ExtendedArray();
      var i = 1;
      while(i <= QUANTITY_COUNT)
      {
         if(nQuantity >= this._oData["quantity" + i])
         {
            eaQuantities.push({label:"x" + this._oData["quantity" + i],index:i});
         }
         i = i + 1;
      }
      this._cbQuantity.dataProvider = eaQuantities;
      this._cbQuantity.selectedIndex = this._nLastQuantityIndex == undefined || this._nLastQuantityIndex > eaQuantities.length ? 0 : this._nLastQuantityIndex - 1;
   }
   function showItem(oItem, nMode)
   {
      var bNewItem = oItem.unicID != this._oSelectedItem.unicID;
      this._oSelectedItem = oItem;
      this._itvItemViewer.itemData = oItem;
      var sRefusal = this.getRefusal(oItem);
      if(sRefusal != undefined && nMode == MODE_ADD)
      {
         this.setMode(MODE_BAD_ITEM);
         this._txtBadItem.text = this.api.lang.getText(sRefusal);
         return undefined;
      }
      this.setMode(nMode);
      if(bNewItem)
      {
         this._nLastQuantityIndex = undefined;
         this._nLastPrice = undefined;
         this._lblMiddlePrice.text = "";
         this._mcPricesGrid.showItem(oItem);
         this.api.network.Exchange.getItemMiddlePriceInBigStore(oItem.unicID);
      }
      if(nMode == MODE_REMOVE)
      {
         this._lblQuantityValue.text = "x" + oItem.Quantity;
         this._tiPrice.text = String(oItem.price);
         this._lblTaxTimeValue.text = oItem.remainingHours + "h";
         return undefined;
      }
      this.showQuantities(oItem.Quantity);
      this._tiPrice.text = this._nLastPrice == undefined ? "" : String(this._nLastPrice);
      this.showTax();
      this._tiPrice.setFocus();
   }
   function showLineItem(oItem)
   {
      this._itvItemViewer.itemData = oItem;
   }
   function getTax()
   {
      var nPrice = _global.parseInt(this._tiPrice.text,10);
      if(_global.isNaN(nPrice) || this._oData.tax == 0)
      {
         return 0;
      }
      return Math.max(1,Math.round(nPrice * this._oData.tax / 100));
   }
   function showTax()
   {
      this._lblTaxTimeValue.text = dofus.graphics.gapi.ui.bigstore.BigStoreTexts.formatKamas(this.api,this.getTax());
   }
   function setMiddlePrice(nUnicID, nPrice)
   {
      if(nUnicID == this._oSelectedItem.unicID)
      {
         this._lblMiddlePrice.text = dofus.graphics.gapi.ui.bigstore.BigStoreTexts.getMiddlePrice(this.api,nPrice);
      }
   }
   function showError(sName, sKey)
   {
      this.gapi.loadUIComponent("AskOk",sName,{title:this.api.lang.getText("ERROR_WORD"),text:this.api.lang.getText(sKey)});
   }
   function askSell()
   {
      var nPrice = _global.parseInt(this._tiPrice.text,10);
      var nIndex = Number(this._cbQuantity.selectedItem.index);
      if(_global.isNaN(nPrice) || nPrice == 0)
      {
         this.showError("AksOkBadPrice","ERROR_INVALID_PRICE");
         return undefined;
      }
      if(_global.isNaN(nIndex) || nIndex == 0)
      {
         this.showError("AksOkBadQuantity","ERROR_INVALID_QUANTITY");
         return undefined;
      }
      var oTexts = dofus.graphics.gapi.ui.bigstore.BigStoreTexts;
      var nQuantity = this._oData["quantity" + nIndex];
      var sText = this.api.lang.getText("DO_U_SELL_ITEM_BIGSTORE_WITH_TAXES",["x" + nQuantity + " " + this._oSelectedItem.name,oTexts.formatKamas(this.api,nPrice),oTexts.formatKamas(this.api,this.getTax())]);
      var mcAsk = this.gapi.loadUIComponent("AskYesNo","AskYesNoSell",{title:this.api.lang.getText("BIGSTORE"),text:sText,params:{item:this._oSelectedItem,left:this._oSelectedItem.Quantity - nQuantity,quantityIndex:nIndex,price:nPrice}});
      mcAsk.addEventListener("yes",this);
   }
   function yes(oEvent)
   {
      var oParams = oEvent.target.params;
      this._nLastQuantityIndex = oParams.quantityIndex;
      this._nLastPrice = oParams.price;
      this.api.network.Exchange.movementItem(true,oParams.item.ID,oParams.quantityIndex,oParams.price);
      if(oParams.left < this._oData.quantity1)
      {
         this.clearItem();
         return undefined;
      }
      this.showQuantities(oParams.left);
   }
   // Le serveur vient d'ajouter ou de retirer un lot
   function onStockChanged()
   {
      var eaStock = this._oData.inventory;
      this._winInventory2.title = this.api.lang.getText("SHOP_STOCK") + " (" + eaStock.length + "/" + this._oData.maxItemCount + ")";
      var nTotal = 0;
      var i = 0;
      while(i < eaStock.length)
      {
         nTotal += eaStock[i].price;
         i = i + 1;
      }
      this._lblKama.text = dofus.graphics.gapi.ui.bigstore.BigStoreTexts.formatKamas(this.api,nTotal);
      this._ssStock.refresh();
   }
   function modelChanged(oEvent)
   {
      this._livInventory2.dataProvider = this._oData.inventory;
      this.onStockChanged();
   }
   function change(oEvent)
   {
      if(this._nMode == MODE_ADD)
      {
         this.showTax();
      }
   }
   function onShortcut(sShortcut)
   {
      if(sShortcut != "ACCEPT_CURRENT_DIALOG" || this._oSelectedItem == undefined)
      {
         return true;
      }
      this.click({target:this._nMode != MODE_REMOVE ? this._btnAdd : this._btnRemove});
      return false;
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnAdd:
            if(this._nMode == MODE_ADD)
            {
               this.askSell();
            }
            break;
         case this._btnRemove:
            this._ssStock.remove();
            if(this._nMode == MODE_REMOVE)
            {
               this.clearItem();
            }
            break;
         case this._btnClose:
            this.callClose();
            break;
         case this._btnSwitchToBuy:
            this.api.network.Exchange.request(11,this._oData.npcID);
            break;
         case this._btnFilterSell:
            this.enableFilter(this._btnFilterSell.selected);
            this.api.kernel.OptionsManager.setOption("BigStoreSellFilter",this._btnFilterSell.selected);
         default:
            return;
      }
   }
   function selectedItem(oEvent)
   {
      if(oEvent.item == undefined)
      {
         this.clearItem();
         return undefined;
      }
      if(oEvent.target == this._livInventory)
      {
         this._ssStock.clear();
         this._livInventory2.setFilter(this._livInventory.currentFilterID);
         this.showItem(oEvent.item,MODE_ADD);
         return undefined;
      }
      this._livInventory.setFilter(this._livInventory2.currentFilterID);
      this.showItem(oEvent.item,MODE_REMOVE);
   }
   function over(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnTypes:
            this.gapi.showTooltip(dofus.graphics.gapi.ui.bigstore.BigStoreTexts.getRules(this.api,this._oData),oEvent.target,20);
            break;
         case this._btnFilterSell:
            this.gapi.showTooltip(this.api.lang.getText("BIGSTORE_SELL_FILTER_OVER"),oEvent.target,-20);
            break;
         case this._lblKama:
            this.gapi.showTooltip(this.api.lang.getText("BIGSTORE_SELL_TOTAL"),oEvent.target,-40);
         default:
            return;
      }
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
