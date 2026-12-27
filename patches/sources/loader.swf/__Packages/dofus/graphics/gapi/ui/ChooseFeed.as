class dofus.graphics.gapi.ui.ChooseFeed extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aFiltersType;
   var _bgh;
   var _btnClose;
   var _btnValid;
   var _cgGrid;
   var _eaDataProvider;
   var _itvItemViewer;
   var _lblNoItem;
   var _mcItvIconBg;
   var _oItem;
   // Lieu de la monture à nourrir dans l'étable ; rien pour la monture équipée
   var mountPlace;
   var _winBg;
   var addToQueue;
   var api;
   var gapi;
   var unloadThis;
   static var CLASS_NAME = "ChooseFeed";
   static var MOUNT_POSITION = 16;
   function ChooseFeed()
   {
      super();
   }
   function set itemsType(aTypes)
   {
      this._aFiltersType = aTypes;
      if(this._eaDataProvider)
      {
         this.updateData();
      }
   }
   function set item(oData)
   {
      this._oItem = oData;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.updateData});
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnValid.addEventListener("click",this);
      this._bgh.addEventListener("click",this);
      this._cgGrid.addEventListener("selectItem",this);
      this._cgGrid.addEventListener("overItem",this);
      this._cgGrid.addEventListener("outItem",this);
      this._cgGrid.addEventListener("dblClickItem",this);
   }
   function initTexts()
   {
      this._btnValid.label = this.api.lang.getText("VALIDATE");
      this._winBg.title = this.api.lang.getText("FEED_ITEM");
      this._lblNoItem.text = this.api.lang.getText("SELECT_ITEM");
   }
   // Le type voulu est un numéro de type, ou le nom d'une propriété de l'objet (Dofus Retro, EMU129-145)
   function isFood(oItem, oFilter)
   {
      var bMatches = typeof oFilter != "string" ? oItem.type == oFilter : oItem[oFilter] == true;
      return bMatches && !oItem.skineable && oItem.position == -1 && oItem.canBeExchange;
   }
   function get isForMount()
   {
      return this._oItem instanceof dofus.datacenter.Mount;
   }
   function askQuantity(oItem)
   {
      var mcPopup = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:oItem.Quantity,max:oItem.Quantity,min:1,params:{oItem:oItem}});
      mcPopup.addEventListener("validate",this);
   }
   function updateData()
   {
      this._eaDataProvider = this.api.datacenter.Player.Inventory;
      this._itvItemViewer._visible = false;
      this._mcItvIconBg._visible = false;
      var _loc2_ = new ank.utils.ExtendedArray();
      var _loc3_;
      var _loc4_;
      for(var k in this._eaDataProvider)
      {
         _loc3_ = this._eaDataProvider[k];
         _loc4_ = 0;
         while(_loc4_ < this._aFiltersType.length)
         {
            if(this.isFood(_loc3_,this._aFiltersType[_loc4_]))
            {
               _loc2_.push(_loc3_);
               break;
            }
            _loc4_ = _loc4_ + 1;
         }
      }
      if(_loc2_.length)
      {
         this._cgGrid.dataProvider = _loc2_;
      }
      else
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("ERROR_NO_FOOD_LIVING_ITEM",[this._oItem.name]),"ERROR_BOX",{name:"noItem",listener:this});
         this.callClose();
      }
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function validate(oEvent)
   {
      if(oEvent.value > 0)
      {
         this.feed(oEvent.params.oItem,false,Math.min(oEvent.value,oEvent.params.oItem.Quantity));
      }
   }
   function feed(oItem, noConfirm, nQuantity)
   {
      if(!oItem.ID)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("SELECT_ITEM"),"ERROR_BOX",{name:"noSelection",listener:this});
         return undefined;
      }
      if(nQuantity == undefined)
      {
         if(this.isForMount && oItem.Quantity > 1)
         {
            this.askQuantity(oItem);
            return undefined;
         }
         nQuantity = 1;
      }
      if(!noConfirm)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("CONFIRM_FOOD_LIVING_ITEM"),"CAUTION_YESNO",{name:"Confirm",params:{oItem:oItem,quantity:nQuantity},listener:this});
         return undefined;
      }
      if(this.isForMount)
      {
         if(this.mountPlace == undefined)
         {
            this.api.network.Items.movement(oItem.ID,MOUNT_POSITION,nQuantity);
         }
         else
         {
            this.api.network.Exchange.feedMount(this.mountPlace,this._oItem.ID,oItem.ID,nQuantity);
         }
         this.callClose();
         return undefined;
      }
      this.api.kernel.SpeakingItemsManager.triggerPrivateEvent(dofus.managers.SpeakingItemsManager.SPEAK_TRIGGER_FEED);
      this.api.network.Items.feed(this._oItem.ID,this._oItem.position,oItem.ID);
      this.callClose();
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._bgh:
         case this._btnClose:
            this.callClose();
            break;
         case this._btnValid:
            this.feed(this._cgGrid.selectedItem.contentData);
         default:
            return;
      }
   }
   function dblClickItem(oEvent)
   {
      this.feed(oEvent.target.contentData);
   }
   function selectItem(oEvent)
   {
      this._itvItemViewer.itemData = oEvent.target.contentData;
      this._itvItemViewer._visible = true;
      this._mcItvIconBg._visible = true;
      this._lblNoItem._visible = false;
   }
   function overItem(oEvent)
   {
      this.gapi.showTooltip(oEvent.target.contentData.name,oEvent.target,-20,undefined,oEvent.target.contentData.style + "ToolTip");
   }
   function outItem(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function yes(oEvent)
   {
      var _loc0_;
      if((_loc0_ = oEvent.target._name) === "AskYesNoConfirm")
      {
         this.feed(oEvent.params.oItem,true,oEvent.params.quantity);
      }
   }
}
