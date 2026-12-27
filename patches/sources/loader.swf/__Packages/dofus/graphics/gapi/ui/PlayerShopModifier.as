class dofus.graphics.gapi.ui.PlayerShopModifier extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnAdd;
   var _btnClose;
   var _btnModify;
   var _btnOffline;
   var _btnRemove;
   var _itvItemViewer;
   var _txtPriceLabel;
   var _lblQuantity;
   var _livInventory;
   var _livInventory2;
   var _mcBuyArrow;
   var _mcPrice;
   var _mcQuantity;
   var _mcSellArrow;
   var _oData;
   var _oDefaultButton;
   var _oSelectedItem;
   var _parent;
   var _tiPrice;
   var _lblKama;
   var _ssStock;
   var _tiQuantity;
   var _winInventory;
   var _winInventory2;
   var _winItemViewer;
   var addToQueue;
   var gapi;
   static var CLASS_NAME = "PlayerShopModifier";
   function PlayerShopModifier()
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
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.initTexts});
      this.hideItemViewer(true);
      this.setAddMode(false);
      this.setModifyMode(false);
   }
   function addListeners()
   {
      this._livInventory.addEventListener("selectedItem",this);
      this._livInventory2.addEventListener("selectedItem",this);
      this._btnAdd.addEventListener("click",this);
      this._btnRemove.addEventListener("click",this);
      this._btnModify.addEventListener("click",this);
      this._btnClose.addEventListener("click",this);
      this._btnOffline.addEventListener("click",this);
      this._btnOffline.addEventListener("over",this);
      this._btnOffline.addEventListener("out",this);
      this._lblKama.addEventListener("over",this);
      this._lblKama.addEventListener("out",this);
      this._lblKama.enableOverEvents = true;
      if(this._oData != undefined)
      {
         this._oData.addEventListener("modelChanged",this);
      }
      else
      {
         ank.utils.Logger.err("[PlayerShop] il n\'y a pas de data");
      }
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
   }
   function initTexts()
   {
      this._btnAdd.label = this.api.lang.getText("PUT_ON_SELL");
      this._btnModify.label = this.api.lang.getText("MODIFY");
      this._lblQuantity.text = this.api.lang.getText("QUANTITY") + " :";
      this._txtPriceLabel.text = this.api.lang.getText("UNIT_PRICE") + " :";
      this._winInventory.title = this.api.datacenter.Player.data.name;
      this._winInventory2.title = this.api.lang.getText("SHOP_STOCK");
   }
   function initData()
   {
      this._ssStock = new dofus.graphics.gapi.ui.bigstore.StockSelection(this.api,this._livInventory2,this._btnRemove);
      this._livInventory.dataProvider = this.api.datacenter.Player.Inventory;
      this._livInventory.kamasProvider = this.api.datacenter.Player;
      this.modelChanged();
   }
   function hideItemViewer(bHide)
   {
      this._itvItemViewer._visible = !bHide;
      this._winItemViewer._visible = !bHide;
      this._mcQuantity._visible = !bHide;
      this._mcPrice._visible = !bHide;
      this._lblQuantity._visible = !bHide;
      this._txtPriceLabel._visible = !bHide;
      this._tiQuantity._visible = !bHide;
      this._tiPrice._visible = !bHide;
      if(bHide)
      {
         this._oSelectedItem = undefined;
      }
   }
   function setAddMode(bActive)
   {
      this._btnAdd._visible = bActive;
      this._mcSellArrow._visible = bActive;
      this._mcQuantity._visible = bActive;
      this._tiQuantity.enabled = true;
      this._tiPrice.tabIndex = 0;
      this._tiQuantity.tabIndex = 1;
      this._oDefaultButton = this._btnAdd;
   }
   function setModifyMode(bActive)
   {
      this._btnModify._visible = bActive;
      this._mcBuyArrow._visible = bActive;
      this._mcQuantity._visible = false;
      this._tiQuantity.enabled = false;
      this._tiPrice.tabIndex = 0;
      this._tiQuantity.tabIndex = undefined;
      this._oDefaultButton = this._btnModify;
   }
   function addToShop(oItem, nQuantity, nPrice)
   {
      this.api.network.Exchange.movementItem(true,oItem.ID,nQuantity,nPrice);
   }
   function modify(oItem, nPrice)
   {
      this.api.network.Exchange.movementItem(true,oItem.ID,0,nPrice);
   }
   function onShortcut(sShortcut)
   {
      if(sShortcut == "ACCEPT_CURRENT_DIALOG" && this._oSelectedItem != undefined)
      {
         this.click({target:this._oDefaultButton});
         return false;
      }
      return true;
   }
   function click(oEvent)
   {
      var _loc3_;
      var _loc4_;
      var _loc5_;
      switch(oEvent.target._name)
      {
         case "_btnRemove":
            this._ssStock.remove();
            if(this._mcBuyArrow._visible)
            {
               this.hideItemViewer(true);
               this.setModifyMode(false);
            }
            break;
         case "_btnModify":
            _loc3_ = _global.parseInt(this._tiPrice.text,10);
            if(_global.isNaN(_loc3_))
            {
               this.gapi.loadUIComponent("AskOk","AksOkBadPrice",{title:this.api.lang.getText("ERROR_WORD"),text:this.api.lang.getText("ERROR_INVALID_PRICE")});
            }
            else
            {
               this.modify(this._oSelectedItem,_loc3_);
               this.hideItemViewer(true);
               this.setModifyMode(false);
            }
            break;
         case "_btnAdd":
            _loc4_ = _global.parseInt(this._tiPrice.text,10);
            _loc5_ = _global.parseInt(this._tiQuantity.text,10);
            if(_global.isNaN(_loc4_))
            {
               this.gapi.loadUIComponent("AskOk","AksOkBadPrice",{title:this.api.lang.getText("ERROR_WORD"),text:this.api.lang.getText("ERROR_INVALID_PRICE")});
            }
            else if(_global.isNaN(_loc5_) || _loc5_ == 0)
            {
               this.gapi.loadUIComponent("AskOk","AksOkBadQuantity",{title:this.api.lang.getText("ERROR_WORD"),text:this.api.lang.getText("ERROR_INVALID_QUANTITY")});
            }
            else
            {
               _loc5_ = Math.min(this._oSelectedItem.Quantity,_loc5_);
               this.addToShop(this._oSelectedItem,_loc5_,_loc4_);
               this.hideItemViewer(true);
               this.setAddMode(false);
            }
            break;
         case "_btnClose":
            this.callClose();
            break;
         case "_btnOffline":
            this.callClose();
            this.api.kernel.GameManager.offlineExchange();
         default:
            return;
      }
   }
   function over(oEvent)
   {
      if(oEvent.target == this._lblKama)
      {
         this.gapi.showTooltip(this.api.lang.getText("SHOP_PLAYER_SELL_TOTAL"),oEvent.target,-40);
      }
      else
      {
         this.gapi.showTooltip(this.api.lang.getText("MERCHANT_MODE"),oEvent.target,-20);
      }
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function selectedItem(oEvent)
   {
      if(oEvent.item == undefined)
      {
         this.hideItemViewer(true);
         this.setAddMode(false);
         this.setModifyMode(false);
      }
      else
      {
         this._oSelectedItem = oEvent.item;
         this.hideItemViewer(false);
         this._itvItemViewer.itemData = oEvent.item;
         switch(oEvent.target._name)
         {
            case "_livInventory":
               this._tiQuantity.text = oEvent.item.Quantity;
               this._tiPrice.text = "";
               this._ssStock.clear();
               this.setModifyMode(false);
               this.setAddMode(true);
               this._livInventory2.setFilter(this._livInventory.currentFilterID);
               break;
            case "_livInventory2":
               this._tiQuantity.text = oEvent.item.Quantity;
               this._tiPrice.text = oEvent.item.price;
               this.setAddMode(false);
               this.setModifyMode(true);
               this._livInventory.setFilter(this._livInventory2.currentFilterID);
         }
         this._tiPrice.setFocus();
      }
   }
   function modelChanged(oEvent)
   {
      this._livInventory2.dataProvider = this._oData.inventory;
      this.onStockChanged();
   }
   // Prix de tout ce qui est en vente (Dofus Retro, EMU129-142)
   function onStockChanged()
   {
      var nTotal = 0;
      var i = 0;
      while(i < this._oData.inventory.length)
      {
         nTotal += this._oData.inventory[i].price * this._oData.inventory[i].Quantity;
         i = i + 1;
      }
      this._lblKama.text = dofus.graphics.gapi.ui.bigstore.BigStoreTexts.formatKamas(this.api,nTotal);
      this._ssStock.refresh();
   }
}
