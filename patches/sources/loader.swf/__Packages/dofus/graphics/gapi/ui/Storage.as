class dofus.graphics.gapi.ui.Storage extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _bMount;
   var _btnClose;
   var _btnRapid;
   var _type;
   var _itvItemViewer;
   var _ivInventoryViewer;
   var _ivInventoryViewer2;
   var _oData;
   var _pbPods;
   var _winInventory;
   var _winInventory2;
   var _winItemViewer;
   var addToQueue;
   static var CLASS_NAME = "Storage";
   static var BANK_TYPE = 5;
   function Storage()
   {
      super();
   }
   function set data(oData)
   {
      this._oData = oData;
   }
   function set isMount(bMount)
   {
      this._bMount = bMount;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      if(this._bMount == true)
      {
         this.api.ui.loadUIComponent("Mount","Mount");
      }
      this.api.network.Exchange.leave();
      return true;
   }
   function createChildren()
   {
      if(this._bMount != true)
      {
         this._pbPods._visible = false;
      }
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.initTransfer});
      this.hideItemViewer(true);
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._ivInventoryViewer.addEventListener("selectedItem",this);
      this._ivInventoryViewer.addEventListener("dblClickItem",this);
      this._ivInventoryViewer.addEventListener("dropItem",this);
      this._ivInventoryViewer.addEventListener("dragKama",this);
      this._ivInventoryViewer2.addEventListener("selectedItem",this);
      this._ivInventoryViewer2.addEventListener("dblClickItem",this);
      this._ivInventoryViewer2.addEventListener("dropItem",this);
      this._ivInventoryViewer2.addEventListener("dragKama",this);
      if(this._oData != undefined)
      {
         this._oData.addEventListener("modelChanged",this);
      }
      else
      {
         ank.utils.Logger.err("[Storage] il n\'y a pas de data");
      }
   }
   // Dépôt groupé de Dofus Retro (EMU129-135), dans le menu « Trier et transférer » du sac. Il remplace le bouton de
   // transfert rapide de core.swf, qui envoyait les objets un par un.
   function initTransfer()
   {
      this._btnRapid._visible = false;
      this._ivInventoryViewer.canTransfer = this._type == BANK_TYPE;
   }
   function initTexts()
   {
      this._winInventory.title = this.api.datacenter.Player.data.name;
      if(this._bMount != true)
      {
         this._winInventory2.title = this.api.lang.getText("STORAGE");
      }
      else
      {
         this._winInventory2.title = this.api.lang.getText("MY_MOUNT");
      }
   }
   function initData()
   {
      if(this._bMount == true)
      {
         this._ivInventoryViewer.showKamas = false;
         this._ivInventoryViewer2.showKamas = false;
      }
      this._ivInventoryViewer.dataProvider = this.api.datacenter.Player.Inventory;
      this._ivInventoryViewer.kamasProvider = this.api.datacenter.Player;
      this._ivInventoryViewer2.kamasProvider = this._oData;
      this.modelChanged();
   }
   function hideItemViewer(bHide)
   {
      this._itvItemViewer._visible = !bHide;
      this._winItemViewer._visible = !bHide;
   }
   function click(oEvent)
   {
      var _loc0_;
      var _temp_1 = _loc0_ = oEvent.target;
      this.callClose();
      _temp_1;
   }
   function selectedItem(oEvent)
   {
      if(oEvent.item == undefined)
      {
         this.hideItemViewer(true);
      }
      else
      {
         this.hideItemViewer(false);
         this._itvItemViewer.itemData = oEvent.item;
         switch(oEvent.target._name)
         {
            case "_ivInventoryViewer":
               this._ivInventoryViewer2.setFilter(this._ivInventoryViewer.currentFilterID);
               break;
            case "_ivInventoryViewer2":
               this._ivInventoryViewer.setFilter(this._ivInventoryViewer2.currentFilterID);
            default:
               return;
         }
      }
   }
   function dblClickItem(oEvent)
   {
      var _loc3_ = oEvent.item;
      if(_loc3_ == undefined)
      {
         return undefined;
      }
      var bStore = oEvent.target == this._ivInventoryViewer;
      var bWholeStack = Key.isDown(Key.CONTROL);
      if(bWholeStack && oEvent.targets.length > 1)
      {
         this.api.network.Exchange.moveWholeItems(oEvent.targets,bStore);
         return undefined;
      }
      this.api.network.Exchange.movementItem(bStore,_loc3_.ID,!bWholeStack ? 1 : _loc3_.Quantity);
   }
   function modelChanged(oEvent)
   {
      this._ivInventoryViewer2.dataProvider = this._oData.inventory;
   }
   function dropItem(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_ivInventoryViewer":
            this.api.network.Exchange.movementItem(false,oEvent.item.ID,oEvent.quantity);
            break;
         case "_ivInventoryViewer2":
            this.api.network.Exchange.movementItem(true,oEvent.item.ID,oEvent.quantity);
         default:
            return;
      }
   }
   function dragKama(oEvent)
   {
      switch(oEvent.target)
      {
         case this._ivInventoryViewer:
            this.api.network.Exchange.movementKama(oEvent.quantity);
            break;
         case this._ivInventoryViewer2:
            this.api.network.Exchange.movementKama(- oEvent.quantity);
         default:
            return;
      }
   }
}
