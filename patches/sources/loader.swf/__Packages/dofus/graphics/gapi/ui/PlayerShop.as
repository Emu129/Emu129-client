class dofus.graphics.gapi.ui.PlayerShop extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnBuy;
   var _btnClose;
   var _btnViewNextMerchant;
   var _btnViewPreviousMerchant;
   var _colors;
   var _itvItemViewer;
   var _ldrArtwork;
   var _livInventory;
   var _livInventory2;
   var _mcBuyArrow;
   var _oData;
   var _oSelectedItem;
   var _winInventory;
   var _winInventory2;
   var _winItemViewer;
   var addToQueue;
   var gapi;
   static var CLASS_NAME = "PlayerShop";
   // Attente avant de pouvoir passer à un autre marchand
   static var MERCHANT_SWITCH_DELAY = 500;
   static var MERCHANT_EXCHANGE_TYPE = 4;
   function PlayerShop()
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
      this.setBuyMode(false);
      this.enableMerchantButtons(false);
   }
   function enableMerchantButtons(bEnabled)
   {
      this._btnViewNextMerchant.enabled = bEnabled;
      this._btnViewPreviousMerchant.enabled = bEnabled;
   }
   function addListeners()
   {
      this._btnViewNextMerchant.addEventListener("click",this);
      this._btnViewPreviousMerchant.addEventListener("click",this);
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
      ank.utils.Timer.setTimer(this,"playershop",this,this.enableMerchantButtons,MERCHANT_SWITCH_DELAY,[true]);
      this._livInventory.addEventListener("selectedItem",this);
      this._livInventory2.addEventListener("selectedItem",this);
      this._btnBuy.addEventListener("click",this);
      this._btnClose.addEventListener("click",this);
      this._ldrArtwork.addEventListener("complete",this);
      if(this._oData != undefined)
      {
         this._oData.addEventListener("modelChanged",this);
      }
      else
      {
         ank.utils.Logger.err("[PlayerShop] il n\'y a pas de data");
      }
   }
   function initTexts()
   {
      this._btnBuy.label = this.api.lang.getText("BUY");
      this._btnViewNextMerchant.label = this.api.lang.getText("NEXT_WORD");
      this._btnViewPreviousMerchant.label = this.api.lang.getText("PREVIOUS_WORD");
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
   function setBuyMode(bActive)
   {
      this._btnBuy._visible = bActive;
      this._mcBuyArrow._visible = bActive;
   }
   function askQuantity(nQte, nPrice)
   {
      var _loc4_ = Math.floor(this.api.datacenter.Player.Kama / nPrice);
      if(_loc4_ > nQte)
      {
         _loc4_ = nQte;
      }
      var _loc5_ = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:_loc4_,min:1,isMaxButtonValidationEnabled:false});
      _loc5_.addEventListener("validate",this);
   }
   function validateBuy(nQuantity)
   {
      if(nQuantity <= 0)
      {
         return undefined;
      }
      nQuantity = Math.min(this._oSelectedItem.Quantity,nQuantity);
      if(this.api.datacenter.Player.Kama < this._oSelectedItem.price * nQuantity)
      {
         this.gapi.loadUIComponent("AskOk","AskOkRich",{title:this.api.lang.getText("ERROR_WORD"),text:this.api.lang.getText("NOT_ENOUGH_RICH")});
         return undefined;
      }
      var sLot = "x" + nQuantity + " " + this._oSelectedItem.name;
      var sPrice = dofus.graphics.gapi.ui.bigstore.BigStoreTexts.formatKamas(this.api,this._oSelectedItem.price * nQuantity);
      var mcAsk = this.gapi.loadUIComponent("AskYesNo","AskYesNoBuy",{title:this.api.lang.getText("MERCHANT"),text:this.api.lang.getText("DO_U_BUY_ITEM_BIGSTORE",[sLot,sPrice]),params:{id:this._oSelectedItem.ID,quantity:nQuantity}});
      mcAsk.addEventListener("yes",this);
      this.hideItemViewer(true);
      this.setBuyMode(false);
   }
   function yes(oEvent)
   {
      this.api.network.Exchange.buy(oEvent.target.params.id,oEvent.target.params.quantity);
   }
   // Marchands de la carte, dans l'ordre de leurs numéros
   function getMerchants()
   {
      var aMerchants = [];
      var oSprites = this.api.gfx.spriteHandler.getSprites().getItems();
      for(var sID in oSprites)
      {
         if(oSprites[sID] instanceof dofus.datacenter.OfflineCharacter)
         {
            aMerchants.push({id:Number(sID),cellNum:oSprites[sID].cellNum});
         }
      }
      aMerchants.sortOn("id",Array.NUMERIC);
      return aMerchants;
   }
   function openOtherMerchant(nStep)
   {
      var aMerchants = this.getMerchants();
      var nCurrentID = this.api.network.Exchange.targetID;
      var nRank = -1;
      var i = 0;
      while(i < aMerchants.length)
      {
         if(aMerchants[i].id == nCurrentID)
         {
            nRank = i;
         }
         i = i + 1;
      }
      var oMerchant = aMerchants[(nRank + nStep + aMerchants.length) % aMerchants.length];
      if(oMerchant == undefined || oMerchant.id == nCurrentID)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("NO_OTHER_MERCHANT_ON_MAP"),"ERROR_CHAT");
         return undefined;
      }
      this.enableMerchantButtons(false);
      this.api.network.Exchange.leave();
      this.api.kernel.GameManager.startExchange(MERCHANT_EXCHANGE_TYPE,oMerchant.id,oMerchant.cellNum);
   }
   function onShortcut(sShortcut)
   {
      if(!this._btnViewNextMerchant.enabled)
      {
         return true;
      }
      switch(sShortcut)
      {
         case "CODE_NEXT":
            this.openOtherMerchant(1);
            return false;
         case "CODE_PREVIOUS":
            this.openOtherMerchant(-1);
            return false;
         default:
            return true;
      }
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
   }
   function click(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_btnBuy":
            if(this._oSelectedItem.Quantity > 1)
            {
               this.askQuantity(this._oSelectedItem.Quantity,this._oSelectedItem.price);
            }
            else
            {
               this.validateBuy(1);
            }
            break;
         case "_btnViewNextMerchant":
            this.openOtherMerchant(1);
            break;
         case "_btnViewPreviousMerchant":
            this.openOtherMerchant(-1);
            break;
         case "_btnClose":
            this.callClose();
         default:
            return;
      }
   }
   function selectedItem(oEvent)
   {
      if(oEvent.item == undefined)
      {
         this.hideItemViewer(true);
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
               this.setBuyMode(false);
               this._livInventory2.setFilter(this._livInventory.currentFilterID);
               break;
            case "_livInventory2":
               this.setBuyMode(true);
               this._livInventory.setFilter(this._livInventory2.currentFilterID);
            default:
               return;
         }
      }
   }
   function validate(oEvent)
   {
      this.validateBuy(oEvent.value);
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
