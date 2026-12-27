class dofus.graphics.gapi.ui.Exchange extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnClose;
   var _btnFilterEquipement;
   var _btnFilterNonEquipement;
   var _btnFilterRessoureces;
   var _btnPrivateChat;
   var _btnSelectedFilterButton;
   var _btnValidate;
   var _cbTypes;
   var _cgDistant;
   var _cgGrid;
   var _cgLocal;
   var _eaDataProvider;
   var _eaDistantDataProvider;
   var _eaLocalDataProvider;
   var _eaReadyDataProvider;
   var _itvItemViewer;
   var _lblDistantKama;
   var _lblFilter;
   var _lblKama;
   var _lblLocalKama;
   var _mcBlink;
   var _winDistant;
   var _winInventory;
   var _winItemViewer;
   var _winLocal;
   var addToQueue;
   var api;
   var gapi;
   var setMovieClipTransform;
   static var CLASS_NAME = "Exchange";
   // Filtres et recherche de Dofus Retro, comme dans l'inventaire (EMU129-142)
   static var FILTER_BUTTONS = {_btnFilterEquipement:"equipement",_btnFilterNonEquipement:"nonequipement",_btnFilterRessoureces:"resources",_btnFilterSoul:"soul",_btnFilterRunes:"runes",_btnFilterCeremonials:"ceremonial"};
   static var FILTERS_Y = 93;
   static var CREATED_FILTERS_X = 483;
   static var FILTER_STEP = 22;
   static var SEARCH_X = 417;
   static var SEARCH_Y = 117;
   static var SEARCH_WIDTH = 172;
   static var WEIGHT_X = 573;
   static var WEIGHT_Y = 98;
   var _isSearch;
   var _pwWeight;
   static var READY_COLOR = {ra:70,rb:0,ga:70,gb:0,ba:70,bb:0};
   static var NON_READY_COLOR = {ra:100,rb:0,ga:100,gb:0,ba:100,bb:0};
   static var DELAY_BEFORE_VALIDATE = 3000;
   var _nDistantReadyState = false;
   var _nSelectedTypeID = 0;
   function Exchange()
   {
      super();
   }
   function set dataProvider(eaDataProvider)
   {
      this._eaDataProvider.removeEventListener("modelChanged",this);
      this._eaDataProvider = eaDataProvider;
      this._eaDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
   }
   function set localDataProvider(eaLocalDataProvider)
   {
      this._eaLocalDataProvider.removeEventListener("modelChange",this);
      this._eaLocalDataProvider = eaLocalDataProvider;
      this._eaLocalDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
   }
   function set distantDataProvider(eaDistantDataProvider)
   {
      this._eaDistantDataProvider.removeEventListener("modelChange",this);
      this._eaDistantDataProvider = eaDistantDataProvider;
      this._eaDistantDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
   }
   function set readyDataProvider(eaReadyDataProvider)
   {
      this._eaReadyDataProvider.removeEventListener("modelChange",this);
      this._eaReadyDataProvider = eaReadyDataProvider;
      this._eaReadyDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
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
      this._btnSelectedFilterButton = this._btnFilterEquipement;
      this.createFilters();
      this.addToQueue({object:this,method:this.initData});
      this.hideItemViewer(true);
      this.addToQueue({object:this,method:this.initTexts});
      this._btnPrivateChat._visible = this.api.datacenter.Exchange.distantPlayerID > 0;
      this.gapi.unloadLastUIAutoHideComponent();
   }
   function createFilters()
   {
      var btnFactory = dofus.graphics.gapi.controls.inventory.FilterButton;
      var oViewer = dofus.graphics.gapi.controls.InventoryViewer;
      btnFactory.create(this,"_btnFilterSoul",CREATED_FILTERS_X,FILTERS_Y,oViewer.SOUL_ICON);
      btnFactory.create(this,"_btnFilterRunes",CREATED_FILTERS_X + FILTER_STEP,FILTERS_Y,oViewer.RUNES_ICON);
      btnFactory.create(this,"_btnFilterCeremonials",CREATED_FILTERS_X + 2 * FILTER_STEP,FILTERS_Y,oViewer.CEREMONIAL_ICON);
      this._btnFilterEquipement._y = FILTERS_Y;
      this._btnFilterNonEquipement._y = FILTERS_Y;
      this._btnFilterRessoureces._y = FILTERS_Y;
      this._lblFilter._visible = false;
      this.moveWeight();
      this._isSearch = new dofus.graphics.gapi.controls.inventory.ItemSearch(this,this.api,this._cbTypes,SEARCH_X,SEARCH_Y,SEARCH_WIDTH);
   }
   // La jauge de poids n'a pas de nom dans la fenêtre
   function moveWeight()
   {
      for(var k in this)
      {
         if(this[k] instanceof dofus.graphics.gapi.controls.PlayerWeight)
         {
            this[k]._x = WEIGHT_X;
            this[k]._y = WEIGHT_Y;
         }
      }
   }
   function refreshSearch()
   {
      this.updateData();
   }
   function addListeners()
   {
      for(var sName in FILTER_BUTTONS)
      {
         this[sName].addEventListener("click",this);
         this[sName].addEventListener("over",this);
         this[sName].addEventListener("out",this);
      }
      this._isSearch.addListeners();
      this._cgGrid.multipleSelection = true;
      this._cgLocal.multipleSelection = true;
      this._cgDistant.addEventListener("overItem",this);
      this._cgDistant.addEventListener("outItem",this);
      this._cgGrid.addEventListener("overItem",this);
      this._cgGrid.addEventListener("outItem",this);
      this._cgLocal.addEventListener("overItem",this);
      this._cgLocal.addEventListener("outItem",this);
      this._cgGrid.addEventListener("dblClickItem",this);
      this._cgGrid.addEventListener("dropItem",this);
      this._cgGrid.addEventListener("dragItem",this);
      this._cgGrid.addEventListener("selectItem",this);
      this._cgLocal.addEventListener("dblClickItem",this);
      this._cgLocal.addEventListener("dropItem",this);
      this._cgLocal.addEventListener("dragItem",this);
      this._cgLocal.addEventListener("selectItem",this);
      this._cgDistant.addEventListener("selectItem",this);
      this._btnClose.addEventListener("click",this);
      this.api.datacenter.Exchange.addEventListener("localKamaChange",this);
      this.api.datacenter.Exchange.addEventListener("distantKamaChange",this);
      this._btnValidate.addEventListener("click",this);
      this._btnPrivateChat.addEventListener("click",this);
      this._cbTypes.addEventListener("itemSelected",this);
   }
   function initTexts()
   {
      this._winInventory.title = this.api.datacenter.Player.data.name;
      this._winDistant.title = this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Exchange.distantPlayerID).name;
      this._btnValidate.label = this.api.lang.getText("ACCEPT");
      this._lblKama.text = new ank.utils.ExtendedString(this.api.datacenter.Player.Kama).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
      this._btnPrivateChat.label = this.api.lang.getText("WISPER_MESSAGE");
   }
   function initData()
   {
      this.dataProvider = this.api.datacenter.Exchange.inventory;
      this.localDataProvider = this.api.datacenter.Exchange.localGarbage;
      this.distantDataProvider = this.api.datacenter.Exchange.distantGarbage;
      this.readyDataProvider = this.api.datacenter.Exchange.readyStates;
   }
   function updateData()
   {
      var _loc2_ = this.api.datacenter.Basics[CLASS_NAME + "_subfilter_" + this._btnSelectedFilterButton._name];
      this._nSelectedTypeID = _loc2_ != undefined && !this._isSearch.isOpen ? _loc2_ : 0;
      var _loc3_ = new ank.utils.ExtendedArray();
      var _loc4_ = new ank.utils.ExtendedArray();
      var _loc5_ = new Object();
      var _loc6_;
      var _loc7_;
      var _loc8_;
      for(var k in this._eaDataProvider)
      {
         _loc6_ = this._eaDataProvider[k];
         _loc7_ = _loc6_.position;
         if(_loc7_ == -1 && dofus.graphics.gapi.controls.inventory.ItemFilter.accepts(FILTER_BUTTONS[this._btnSelectedFilterButton._name],_loc6_) && this._isSearch.accepts(_loc6_))
         {
            if(_loc6_.type == this._nSelectedTypeID || this._nSelectedTypeID == 0)
            {
               _loc3_.push(_loc6_);
            }
            _loc8_ = _loc6_.type;
            if(_loc5_[_loc8_] != true)
            {
               _loc4_.push({label:this.api.lang.getItemTypeText(_loc8_).n,id:_loc8_});
               _loc5_[_loc8_] = true;
            }
         }
      }
      _loc4_.sortOn("label");
      _loc4_.splice(0,0,{label:this.api.lang.getText("WITHOUT_TYPE_FILTER"),id:0});
      this._cbTypes.dataProvider = _loc4_;
      this.setType(this._nSelectedTypeID);
      this._cgGrid.dataProvider = _loc3_;
   }
   function setType(nTypeID)
   {
      var _loc3_ = this._cbTypes.dataProvider;
      var _loc4_ = 0;
      while(_loc4_ < _loc3_.length)
      {
         if(_loc3_[_loc4_].id == nTypeID)
         {
            this._cbTypes.selectedIndex = _loc4_;
            return undefined;
         }
         _loc4_ = _loc4_ + 1;
      }
      this._nSelectedTypeID = 0;
      this._cbTypes.selectedIndex = this._nSelectedTypeID;
   }
   function updateLocalData()
   {
      this._cgLocal.dataProvider = this._eaLocalDataProvider;
      this.hideButtonValidate(true);
      ank.utils.Timer.setTimer(this,"exchange",this,this.hideButtonValidate,DELAY_BEFORE_VALIDATE,[false]);
   }
   function updateDistantData()
   {
      this._cgDistant.dataProvider = this._eaDistantDataProvider;
      this.hideButtonValidate(true);
      ank.utils.Timer.setTimer(this,"exchange",this,this.hideButtonValidate,DELAY_BEFORE_VALIDATE,[false]);
   }
   function updateReadyState()
   {
      var _loc2_ = !this._eaReadyDataProvider[0] ? NON_READY_COLOR : READY_COLOR;
      this.setMovieClipTransform(this._winLocal,_loc2_);
      this.setMovieClipTransform(this._btnValidate,_loc2_);
      this.setMovieClipTransform(this._cgLocal,_loc2_);
      _loc2_ = !this._eaReadyDataProvider[1] ? NON_READY_COLOR : READY_COLOR;
      this.setMovieClipTransform(this._winDistant,_loc2_);
      this.setMovieClipTransform(this._cgDistant,_loc2_);
   }
   function hideButtonValidate(bHide)
   {
      var _loc3_ = !bHide ? NON_READY_COLOR : READY_COLOR;
      this.setMovieClipTransform(this._btnValidate,_loc3_);
      this._btnValidate.enabled = !bHide;
   }
   function hideItemViewer(bHide)
   {
      this._itvItemViewer._visible = !bHide;
      this._winItemViewer._visible = !bHide;
   }
   function validateDrop(sTargetGrid, oItem, nValue)
   {
      if(nValue < 1 || nValue == undefined)
      {
         return undefined;
      }
      if(nValue > oItem.Quantity)
      {
         nValue = oItem.Quantity;
      }
      switch(sTargetGrid)
      {
         case "_cgGrid":
            this.api.network.Exchange.movementItem(false,oItem.ID,nValue);
            break;
         case "_cgLocal":
            this.api.network.Exchange.movementItem(true,oItem.ID,nValue);
         default:
            return;
      }
   }
   function validateKama(nQuantity)
   {
      if(nQuantity > this.api.datacenter.Player.Kama)
      {
         nQuantity = this.api.datacenter.Player.Kama;
      }
      this.api.network.Exchange.movementKama(nQuantity);
   }
   function askKamaQuantity()
   {
      var _loc2_ = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:this.api.datacenter.Exchange.localKama,max:this.api.datacenter.Player.Kama,min:0,params:{targetType:"kama"}});
      _loc2_.addEventListener("validate",this);
   }
   function modelChanged(oEvent)
   {
      switch(oEvent.target)
      {
         case this._eaReadyDataProvider:
            this.updateReadyState();
            return;
         case this._eaLocalDataProvider:
            this.updateLocalData();
            return;
         case this._eaDistantDataProvider:
            this.updateDistantData();
            return;
         case this._eaDataProvider:
            this.updateData();
            return;
         default:
            this.updateData();
            this.updateLocalData();
            this.updateDistantData();
            return;
      }
   }
   function click(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_btnClose":
            this.callClose();
            return;
         case "_btnValidate":
            this.api.network.Exchange.ready();
            return;
         case "_btnPrivateChat":
            if(this.api.datacenter.Exchange.distantPlayerID > 0)
            {
               this.api.kernel.GameManager.askPrivateMessage(this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Exchange.distantPlayerID).name);
            }
            return;
         default:
            if(oEvent.target != this._btnSelectedFilterButton)
            {
               this._btnSelectedFilterButton.selected = false;
               this._btnSelectedFilterButton = oEvent.target;
               this._isSearch.close();
               this.updateData();
               return;
            }
            oEvent.target.selected = true;
            return;
      }
   }
   function dblClickItem(oEvent)
   {
      var _loc3_ = oEvent.target.contentData;
      if(_loc3_ == undefined)
      {
         return undefined;
      }
      if(oEvent.targets.length > 1)
      {
         this.api.network.Exchange.moveWholeItems(oEvent.targets,oEvent.owner == this._cgGrid);
         return undefined;
      }
      var _loc4_ = !Key.isDown(Key.CONTROL) ? 1 : _loc3_.Quantity;
      var _loc5_ = oEvent.owner._name;
      switch(_loc5_)
      {
         case "_cgGrid":
            this.validateDrop("_cgLocal",_loc3_,_loc4_);
            break;
         case "_cgLocal":
            this.validateDrop("_cgGrid",_loc3_,_loc4_);
         default:
            return;
      }
   }
   function dragItem(oEvent)
   {
      this.gapi.removeCursor();
      if(oEvent.target.contentData == undefined)
      {
         return undefined;
      }
      this.gapi.setCursor(oEvent.target.contentData);
   }
   function dropItem(oEvent)
   {
      var _loc3_ = this.gapi.getCursor();
      if(_loc3_ == undefined)
      {
         return undefined;
      }
      this.gapi.removeCursor();
      var _loc4_ = oEvent.target._parent._parent._name;
      switch(_loc4_)
      {
         case "_cgGrid":
            if(_loc3_.position == -1)
            {
               return undefined;
            }
            break;
         case "_cgLocal":
            if(_loc3_.position == -2)
            {
               return undefined;
            }
      }
      var _loc5_;
      if(_loc3_.Quantity > 1)
      {
         _loc5_ = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:_loc3_.Quantity,params:{targetType:"item",oItem:_loc3_,targetGrid:_loc4_}});
         _loc5_.addEventListener("validate",this);
      }
      else
      {
         this.validateDrop(_loc4_,_loc3_,1);
      }
   }
   function selectItem(oEvent)
   {
      if(oEvent.target.contentData == undefined)
      {
         this.hideItemViewer(true);
      }
      else
      {
         if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
         {
            this.api.kernel.GameManager.insertItemInChat(oEvent.target.contentData);
            return undefined;
         }
         this.hideItemViewer(false);
         this._itvItemViewer.itemData = oEvent.target.contentData;
      }
   }
   function validate(oEvent)
   {
      switch(oEvent.params.targetType)
      {
         case "item":
            this.validateDrop(oEvent.params.targetGrid,oEvent.params.oItem,oEvent.value);
            break;
         case "kama":
            this.validateKama(oEvent.value);
         default:
            return;
      }
   }
   function localKamaChange(oEvent)
   {
      this._lblLocalKama.text = new ank.utils.ExtendedString(oEvent.value).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
      this._lblKama.text = new ank.utils.ExtendedString(this.api.datacenter.Player.Kama - oEvent.value).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
      this.hideButtonValidate(true);
      ank.utils.Timer.setTimer(this,"exchange",this,this.hideButtonValidate,DELAY_BEFORE_VALIDATE,[false]);
   }
   function distantKamaChange(oEvent)
   {
      this._mcBlink.play();
      this._lblDistantKama.text = new ank.utils.ExtendedString(oEvent.value).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
      this.hideButtonValidate(true);
      ank.utils.Timer.setTimer(this,"exchange",this,this.hideButtonValidate,DELAY_BEFORE_VALIDATE,[false]);
   }
   function itemSelected(oEvent)
   {
      var _loc0_;
      if((_loc0_ = oEvent.target._name) === "_cbTypes")
      {
         this._nSelectedTypeID = this._cbTypes.selectedItem.id;
         this.api.datacenter.Basics[CLASS_NAME + "_subfilter_" + this._btnSelectedFilterButton._name] = this._nSelectedTypeID;
         this.updateData();
      }
   }
   function over(oEvent)
   {
      this.api.ui.showTooltip(dofus.graphics.gapi.controls.inventory.ItemFilter.getLabel(this.api,FILTER_BUTTONS[oEvent.target._name]),oEvent.target,-20);
   }
   function overItem(oEvent)
   {
      var oItem = oEvent.target.contentData;
      if(oItem != undefined)
      {
         this.gapi.showTooltip(oItem.name,oEvent.target,-20,undefined,oItem.style + "ToolTip");
      }
   }
   function outItem(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
