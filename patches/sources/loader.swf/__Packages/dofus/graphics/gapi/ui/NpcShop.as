class dofus.graphics.gapi.ui.NpcShop extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnBuy;
   var _btnClose;
   var _btnSell;
   var _colors;
   var _itvItemViewer;
   var _ldrArtwork;
   var _livInventory;
   var _livInventory2;
   var _mcBuyArrow;
   var _mcSellArrow;
   var _oData;
   var _oSelectedItem;
   var _winInventory;
   var _winInventory2;
   var _winItemViewer;
   var addToQueue;
   var gapi;
   static var CLASS_NAME = "NpcShop";
   function NpcShop()
   {
      super();
   }
   function set data(oData)
   {
      this._oData = oData;
   }
   function set colors(aColors)
   {
      this._colors = aColors;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      this.api.network.Exchange.leave();
      return true;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.initTexts});
      this.hideItemViewer(true);
      this.setSellMode(false);
      this.setBuyMode(false);
      this.gapi.unloadLastUIAutoHideComponent();
   }
   function addListeners()
   {
      this._livInventory.addEventListener("selectedItem",this);
      this._livInventory2.addEventListener("selectedItem",this);
      this._btnSell.addEventListener("click",this);
      this._btnBuy.addEventListener("click",this);
      this._btnClose.addEventListener("click",this);
      this._ldrArtwork.addEventListener("complete",this);
      if(this._oData != undefined)
      {
         this._oData.addEventListener("modelChanged",this);
      }
      else
      {
         ank.utils.Logger.err("[NpcShop] il n\'y a pas de data");
      }
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
   }
   function initTexts()
   {
      this._btnSell.label = this.api.lang.getText("SELL");
      this._btnBuy.label = this.api.lang.getText("BUY");
      this._winInventory.title = this.api.datacenter.Player.data.name;
      this._winInventory2.title = this._oData.name;
   }
   function initData()
   {
      this._livInventory.dataProvider = this.api.datacenter.Player.Inventory;
      this._livInventory.kamasProvider = this.api.datacenter.Player;
      this._ldrArtwork.contentPath = dofus.Constants.ARTWORKS_BIG_PATH + this._oData.gfx + ".swf";
      this.modelChanged();
   }
   function hideItemViewer(bHide)
   {
      this._itvItemViewer._visible = !bHide;
      this._winItemViewer._visible = !bHide;
      if(bHide)
      {
         this._oSelectedItem = undefined;
      }
   }
   function setSellMode(bActive)
   {
      this._btnSell._visible = bActive;
      this._mcSellArrow._visible = bActive;
   }
   function setBuyMode(bActive)
   {
      this._btnBuy._visible = bActive;
      this._mcBuyArrow._visible = bActive;
   }
   function askQuantity(sType, nQty, nPrice, nWeight)
   {
      var _loc6_ = 0;
      var _loc7_;
      var _loc8_;
      if(sType == "buy")
      {
         _loc6_ = Math.floor(this.getOwned() / nPrice);
         if(_loc6_ < 1)
         {
            this.showError("NOT_ENOUGH_RICH");
            return undefined;
         }
         if(nWeight != undefined)
         {
            _loc7_ = this.api.datacenter.Player.maxWeight - this.api.datacenter.Player.currentWeight;
            _loc8_ = Math.floor(_loc7_ / nWeight);
            if(_loc6_ > _loc8_)
            {
               _loc6_ = _loc8_;
            }
            if(_loc6_ < 1)
            {
               this.showError("INVENTORY_FULL");
               return undefined;
            }
         }
      }
      else
      {
         _loc6_ = nQty;
      }
      var _loc9_ = this.gapi.loadUIComponent("PopupQuantityWithDescription","PopupQuantity",{value:1,max:_loc6_,min:1,describer:this,isMaxButtonValidationEnabled:sType == "sell",params:{type:sType,price:nPrice,token:sType == "buy" ? this._oSelectedItem.tokenID : undefined}});
      _loc9_.addEventListener("validate",this);
   }
   function getOwned()
   {
      return dofus.graphics.gapi.controls.inventory.MoneySymbol.getOwned(this.api,this._oSelectedItem.tokenID);
   }
   // Total sous la quantité, qui suit ce que le joueur tape (Dofus Retro, EMU129-142)
   function describeQuantity(nQuantity, oParams)
   {
      return this.api.lang.getText("POPUP_QUANTITY_NPC_SHOP",[dofus.graphics.gapi.ui.bigstore.BigStoreTexts.formatKamas(this.api,nQuantity * oParams.price) + " " + dofus.graphics.gapi.controls.inventory.MoneySymbol.getName(this.api,oParams.token)]);
   }
   function showError(sKey)
   {
      this.gapi.loadUIComponent("AskOk","AskOkRich",{title:this.api.lang.getText("ERROR_WORD"),text:this.api.lang.getText(sKey)});
   }
   function validateBuy(nQuantity)
   {
      if(nQuantity <= 0)
      {
         return undefined;
      }
      if(this.getOwned() < this._oSelectedItem.price * nQuantity)
      {
         this.showError("NOT_ENOUGH_RICH");
         return undefined;
      }
      this.api.network.Exchange.buy(this._oSelectedItem.unicID,nQuantity);
   }
   function validateSell(nQuantity)
   {
      if(nQuantity <= 0)
      {
         return undefined;
      }
      if(nQuantity > this._oSelectedItem.Quantity)
      {
         nQuantity = this._oSelectedItem.Quantity;
      }
      if(!this._oSelectedItem.canBeExchange || this._oSelectedItem.isLock)
      {
         this.showError("CANT_BUY");
         return undefined;
      }
      this.api.network.Exchange.sell(this._oSelectedItem.ID,nQuantity);
      // S'il en reste, la fiche reste ouverte pour en vendre d'autres
      if(nQuantity < this._oSelectedItem.Quantity)
      {
         return undefined;
      }
      this.hideItemViewer(true);
      this.setSellMode(false);
      this.setBuyMode(false);
   }
   function applyColor(mc, zone)
   {
      var _loc4_ = this._colors[zone];
      if(_loc4_ == -1 || _loc4_ == undefined)
      {
         return undefined;
      }
      var _loc5_ = (_loc4_ & 0xFF0000) >> 16;
      var _loc6_ = (_loc4_ & 0xFF00) >> 8;
      var _loc7_ = _loc4_ & 0xFF;
      var _loc8_ = new Color(mc);
      var _loc9_ = new Object();
      _loc9_ = {ra:0,ga:0,ba:0,rb:_loc5_,gb:_loc6_,bb:_loc7_};
      _loc8_.setTransform(_loc9_);
   }
   function modelChanged(oEvent)
   {
      this._livInventory2.dataProvider = this._oData.inventory;
      this._livInventory.showMoney(this._oData.inventory[0].tokenID);
   }
   function click(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_btnBuy":
            this.askQuantity("buy",1,this._oSelectedItem.price,this._oSelectedItem.weight);
            break;
         case "_btnSell":
            this.askQuantity("sell",this._oSelectedItem.Quantity,this._oSelectedItem.price);
            break;
         case "_btnClose":
            this.callClose();
         default:
            return;
      }
   }
   function onShortcut(sShortcut)
   {
      // La fenêtre de quantité ou d'erreur ouverte par-dessus garde la touche Entrée
      var bCovered = this.gapi.getUIComponent("PopupQuantity") != undefined || this.gapi.getUIComponent("AskOkRich") != undefined;
      if(sShortcut != "ACCEPT_CURRENT_DIALOG" || this._oSelectedItem == undefined || bCovered)
      {
         return true;
      }
      this.click({target:this._btnBuy._visible != true ? this._btnSell : this._btnBuy});
      return false;
   }
   function selectedItem(oEvent)
   {
      if(oEvent.item == undefined)
      {
         this.hideItemViewer(true);
         this.setSellMode(false);
         this.setBuyMode(false);
      }
      else
      {
         this._oSelectedItem = oEvent.item;
         this.hideItemViewer(false);
         this._itvItemViewer.itemData = oEvent.item;
         switch(oEvent.target._name)
         {
            case "_livInventory":
               this.setSellMode(true);
               this.setBuyMode(false);
               // Un marchand rachète toujours en kamas
               this._livInventory.showMoney(undefined);
               this._livInventory2.setFilter(this._livInventory.currentFilterID);
               break;
            case "_livInventory2":
               this.setSellMode(false);
               this.setBuyMode(true);
               this._livInventory.showMoney(oEvent.item.tokenID);
               this._livInventory.setFilter(this._livInventory2.currentFilterID);
            default:
               return;
         }
      }
   }
   function validate(oEvent)
   {
      switch(oEvent.params.type)
      {
         case "sell":
            this.validateSell(oEvent.value);
            break;
         case "buy":
            this.validateBuy(oEvent.value);
         default:
            return;
      }
   }
   function complete(oEvent)
   {
      var ref = this;
      this._ldrArtwork.content.stringCourseColor = function(mc, z)
      {
         ref.applyColor(mc,z);
      };
   }
}
