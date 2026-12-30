class dofus.graphics.gapi.controls.ListInventoryViewer extends dofus.graphics.gapi.controls.InventoryViewerWithAllFilter
{
   var _cbTypes;
   var _lblKama;
   var _lstInventory;
   var _mcKamaSymbol;
   var _mcLstPlacer;
   var _nToken;
   var _oDataViewer;
   var _oKamasProvider;
   var addToQueue;
   var api;
   var attachMovie;
   var dispatchEvent;
   var initialized;
   static var CLASS_NAME = "ListInventoryViewer";
   var _bDisplayKama = true;
   var _bDisplayPrices = true;
   function ListInventoryViewer()
   {
      super();
   }
   function set displayKamas(bDisplayKama)
   {
      this._bDisplayKama = bDisplayKama;
      if(this.initialized)
      {
         this.showKamas(bDisplayKama);
      }
   }
   function get list()
   {
      return this._lstInventory;
   }
   function set displayPrices(bDisplayPrices)
   {
      if(this.initialized)
      {
         ank.utils.Logger.err("[displayPrices] impossible après init");
         return;
      }
      this._bDisplayPrices = bDisplayPrices;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      var _loc3_ = !this._bDisplayPrices ? "ListInventoryViewerItemNoPrice" : "ListInventoryViewerItem";
      this.attachMovie("List","_lstInventory",10,{styleName:"LightBrownList",cellRenderer:_loc3_,rowHeight:20});
      this._lstInventory.move(this._mcLstPlacer._x,this._mcLstPlacer._y);
      this._lstInventory.setSize(this._mcLstPlacer._width,this._mcLstPlacer._height);
      this._oDataViewer = this._lstInventory;
      this.showKamas(this._bDisplayKama);
      this.addToQueue({object:this,method:this.addListeners});
      super.createChildren();
      this.addToQueue({object:this,method:this.initData});
   }
   function addListeners()
   {
      super.addListeners();
      this._lstInventory.addEventListener("itemSelected",this);
      this._lstInventory.addEventListener("itemdblClick",this);
      this._lstInventory.addEventListener("itemRollOver",this);
      this._lstInventory.addEventListener("itemRollOut",this);
   }
   // Places du Retro ; il a de plus un filtre « Cartes » entre les runes et les objets d'apparat
   function getLayout()
   {
      return {x:[27,49,71,5,93,115,137],y:4,search:{x:5,y:26,width:161}};
   }
   function initData()
   {
      this.kamaChanged({value:this._oKamasProvider.Kama});
   }
   function showKamas(bShow)
   {
      this._lblKama._visible = bShow;
      this._mcKamaSymbol._visible = bShow;
   }
   // La bourse compte ce jeton, ou des kamas s'il n'y en a pas
   function showMoney(nToken)
   {
      dofus.graphics.gapi.controls.inventory.MoneySymbol.show(this,this._mcKamaSymbol,nToken,this._bDisplayKama);
      this._nToken = nToken;
      this.kamaChanged();
   }
   function kamaChanged(oEvent)
   {
      super.kamaChanged({value:this._nToken == undefined ? this._oKamasProvider.Kama : dofus.graphics.gapi.controls.inventory.MoneySymbol.getOwned(this.api,this._nToken)});
   }
   function modelChanged()
   {
      super.modelChanged();
      if(this._nToken != undefined)
      {
         this.kamaChanged();
      }
   }
   function itemSelected(oEvent)
   {
      super.itemSelected(oEvent);
      if(oEvent.target != this._cbTypes)
      {
         if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY) && oEvent.row.item != undefined)
         {
            this.api.kernel.GameManager.insertItemInChat(oEvent.row.item);
            return undefined;
         }
         this.dispatchEvent({type:"selectedItem",item:oEvent.row.item,targets:oEvent.targets});
      }
   }
   function itemdblClick(oEvent)
   {
      this.dispatchEvent({type:"itemdblClick",item:oEvent.row.item,targets:oEvent.targets});
   }
   function itemRollOver(oEvent)
   {
      this.dispatchEvent({type:"rollOverItem",item:oEvent.row.item,targets:oEvent.targets});
   }
   function itemRollOut(oEvent)
   {
      this.dispatchEvent({type:"rollOutItem",item:oEvent.row.item,targets:oEvent.targets});
   }
}
