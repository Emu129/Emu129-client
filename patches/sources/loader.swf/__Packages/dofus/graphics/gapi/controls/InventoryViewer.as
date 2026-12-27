class dofus.graphics.gapi.controls.InventoryViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnMoreChoice;
   var _btnSelectedFilterButton;
   var _cbTypes;
   var _eaDataProvider;
   var _iifFilter;
   var _lblFilter;
   var _lblKama;
   var _isSearch;
   var _nCurrentFilterID;
   var _name;
   var _oDataViewer;
   var _oKamasProvider;
   var _sCurrentSort;
   var addToQueue;
   var gapi;
   var initialized;
   static var CLASS_NAME = "InventoryViewer";
   // Filtres de Dofus Retro (EMU129-135). Le numéro d'un filtre est son rang dans ces deux tableaux.
   static var FILTER_ID_EQUIPEMENT = 0;
   static var FILTER_ID_NONEQUIPEMENT = 1;
   static var FILTER_ID_RESSOURECES = 2;
   static var FILTER_ID_ALL = 3;
   static var FILTERS = ["equipement","nonequipement","resources","all","soul","runes","ceremonial"];
   static var FILTER_BUTTONS = ["_btnFilterEquipement","_btnFilterNonEquipement","_btnFilterRessoureces","_btnFilterAll","_btnFilterSoul","_btnFilterRunes","_btnFilterCeremonials"];
   static var SOUL_ICON = "FilterIcon8";
   static var RUNES_ICON = "FilterIcon10";
   static var CEREMONIAL_ICON = "FilterIcon11";
   // Objets d'une même demande de dépôt : au-delà, le message dépasserait la taille que le serveur accepte
   static var TRANSFER_BATCH = 500;
   var _bCanTransfer = false;
   var _bAutoFilter = true;
   var _bFilterAtStart = true;
   var _nSelectedTypeID = 0;
   var _nLastProviderLen = 0;
   var _nLastFilterID = -1;
   function InventoryViewer()
   {
      super();
   }
   function set dataProvider(eaDataProvider)
   {
      this._eaDataProvider.removeEventListener("modelChanged",this);
      this._eaDataProvider = eaDataProvider;
      this._eaDataProvider.addEventListener("modelChanged",this);
      if(this.initialized)
      {
         this.modelChanged();
      }
   }
   function get dataProvider()
   {
      return this._eaDataProvider;
   }
   function set kamasProvider(oKamasProvider)
   {
      oKamasProvider.removeEventListener("kamaChanged",this);
      this._oKamasProvider = oKamasProvider;
      oKamasProvider.addEventListener("kamaChanged",this);
      if(this.initialized)
      {
         this.kamaChanged();
      }
   }
   function set autoFilter(bAutoFilter)
   {
      this._bAutoFilter = bAutoFilter;
   }
   function set filterAtStart(bFilterAtStart)
   {
      this._bFilterAtStart = bFilterAtStart;
   }
   // Le contenu peut-il être déposé d'un coup dans le coffre ouvert ?
   function set canTransfer(bCanTransfer)
   {
      this._bCanTransfer = bCanTransfer;
   }
   function get currentFilterID()
   {
      return this._nCurrentFilterID;
   }
   function get customInventoryFilter()
   {
      return this._iifFilter;
   }
   function set customInventoryFilter(iif)
   {
      this._iifFilter = iif;
      if(this.initialized)
      {
         this.modelChanged();
      }
   }
   function get selectedItem()
   {
      return this._oDataViewer.selectedIndex;
   }
   function setFilter(nFilter)
   {
      if(nFilter == this._nCurrentFilterID)
      {
         return undefined;
      }
      var btn = this[FILTER_BUTTONS[nFilter]];
      if(btn == undefined)
      {
         return undefined;
      }
      this.click({target:btn});
      btn.selected = true;
   }
   // Place des boutons, donnée par chaque fenêtre : {x:[abscisse de chaque filtre], y, more, search:{x,y,width}}
   function getLayout()
   {
      return undefined;
   }
   function createFilters()
   {
      var oLayout = this.getLayout();
      var btnFactory = dofus.graphics.gapi.controls.inventory.FilterButton;
      btnFactory.create(this,"_btnFilterSoul",0,0,SOUL_ICON);
      btnFactory.create(this,"_btnFilterRunes",0,0,RUNES_ICON);
      btnFactory.create(this,"_btnFilterCeremonials",0,0,CEREMONIAL_ICON);
      var i = 0;
      while(i < FILTER_BUTTONS.length)
      {
         var btn = this[FILTER_BUTTONS[i]];
         btn._x = oLayout.x[i];
         btn._y = oLayout.y;
         i = i + 1;
      }
      this._btnMoreChoice._y = oLayout.y;
      this._lblFilter._visible = false;
      this._isSearch = new dofus.graphics.gapi.controls.inventory.ItemSearch(this,this.api,this._cbTypes,oLayout.search.x,oLayout.search.y,oLayout.search.width);
   }
   function createChildren()
   {
      this.createFilters();
      if(this._bFilterAtStart)
      {
         if(this._bAutoFilter)
         {
            this.addToQueue({object:this,method:this.setPreferedFilter});
         }
         else
         {
            this.addToQueue({object:this,method:this.setFilter,params:[this.getDefaultFilter()]});
         }
      }
   }
   function addListeners()
   {
      var i = 0;
      while(i < FILTER_BUTTONS.length)
      {
         this.listenToButton(this[FILTER_BUTTONS[i]]);
         i = i + 1;
      }
      this.listenToButton(this._btnMoreChoice);
      this._isSearch.addListeners();
      this._cbTypes.addEventListener("itemSelected",this);
   }
   function listenToButton(btn)
   {
      btn.addEventListener("click",this);
      btn.addEventListener("over",this);
      btn.addEventListener("out",this);
   }
   function getDefaultFilter()
   {
      return FILTER_ID_EQUIPEMENT;
   }
   function setPreferedFilter()
   {
      var aCounts = [{count:0,id:FILTER_ID_EQUIPEMENT},{count:0,id:FILTER_ID_NONEQUIPEMENT},{count:0,id:FILTER_ID_RESSOURECES}];
      for(var k in this._eaDataProvider)
      {
         var sCategory = dofus.graphics.gapi.controls.inventory.ItemFilter.getCategory(this._eaDataProvider[k]);
         var i = 0;
         while(i < aCounts.length)
         {
            if(FILTERS[aCounts[i].id] == sCategory)
            {
               aCounts[i].count++;
            }
            i = i + 1;
         }
      }
      aCounts.sortOn("count",Array.NUMERIC);
      this.setFilter(aCounts[2].id);
   }
   function isListed(oItem)
   {
      return oItem.position == -1 && dofus.graphics.gapi.controls.inventory.ItemFilter.accepts(FILTERS[this._nCurrentFilterID],oItem) && (this._iifFilter == undefined || this._iifFilter.isItemListed(oItem)) && this._isSearch.accepts(oItem);
   }
   function updateData()
   {
      // Pendant une recherche, le type choisi auparavant ne cache rien
      var nTypeID = !this._isSearch.isOpen ? this.api.datacenter.Basics[this.getTypeKey()] : 0;
      this._nSelectedTypeID = nTypeID != undefined ? nTypeID : 0;
      var eaListed = new ank.utils.ExtendedArray();
      var eaTypes = new ank.utils.ExtendedArray();
      var oKnownTypes = new Object();
      for(var k in this._eaDataProvider)
      {
         var oItem = this._eaDataProvider[k];
         if(this.isListed(oItem))
         {
            var nType = oItem.type;
            if(nType == this._nSelectedTypeID || this._nSelectedTypeID == 0)
            {
               eaListed.push(oItem);
            }
            if(oKnownTypes[nType] != true)
            {
               eaTypes.push({label:this.api.lang.getItemTypeText(nType).n,id:nType});
               oKnownTypes[nType] = true;
            }
         }
      }
      eaTypes.sortOn("label");
      eaTypes.splice(0,0,{label:this.api.lang.getText("WITHOUT_TYPE_FILTER"),id:0});
      this._cbTypes.dataProvider = eaTypes;
      this.setType(this._nSelectedTypeID);
      this._oDataViewer.dataProvider = eaListed;
      this.sortInventory(this._sCurrentSort);
   }
   // Le type choisi est retenu pour chaque filtre de chaque fenêtre
   function getTypeKey()
   {
      return CLASS_NAME + "_subfilter_" + this._btnSelectedFilterButton._name + "_" + this._name;
   }
   function refreshSearch()
   {
      this.updateData();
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
   function resetSort()
   {
      if(this._sCurrentSort == undefined)
      {
         return undefined;
      }
      this._sCurrentSort = undefined;
      this.updateData();
   }
   // Dépose dans le coffre ouvert tout ce que montre la fenêtre, ou seulement ce que le coffre contient déjà
   function transferAll(bOnlyStored)
   {
      var eaListed = this._oDataViewer.dataProvider;
      var aIDs = [];
      var i = 0;
      while(i < eaListed.length)
      {
         if(!eaListed[i].isLock)
         {
            aIDs.push(eaListed[i].ID);
         }
         i = i + 1;
      }
      while(aIDs.length > 0)
      {
         this.api.network.send("ET" + (!bOnlyStored ? "1" : "2") + "|" + aIDs.splice(0,TRANSFER_BATCH).join(","),false);
      }
   }
   function sortInventory(sField)
   {
      if(!sField)
      {
         return undefined;
      }
      this._oDataViewer.dataProvider.sortOn(sField,Array.NUMERIC);
      this._sCurrentSort = sField;
      this._nLastProviderLen = this._oDataViewer.dataProvider.length;
      this._nLastFilterID = this._nCurrentFilterID;
      this._oDataViewer.modelChanged();
   }
   function modelChanged()
   {
      this.updateData();
   }
   function kamaChanged(oEvent)
   {
      if(oEvent.value == undefined)
      {
         this._lblKama.text = "0";
      }
      else
      {
         this._lblKama.text = new ank.utils.ExtendedString(oEvent.value).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
      }
   }
   function click(oEvent)
   {
      var _loc3_;
      if(oEvent.target == this._btnMoreChoice)
      {
         _loc3_ = this.api.ui.createPopupMenu();
         _loc3_.addItem(this.api.lang.getText("ORDER_RESET"),this,this.resetSort,[],this._sCurrentSort != undefined);
         _loc3_.addItem(this.api.lang.getText("INVENTORY_DATE_SORT"),this,this.sortInventory,["_itemDateId"]);
         _loc3_.addItem(this.api.lang.getText("INVENTORY_NAME_SORT"),this,this.sortInventory,["_itemName"]);
         _loc3_.addItem(this.api.lang.getText("INVENTORY_TYPE_SORT"),this,this.sortInventory,["_itemType"]);
         _loc3_.addItem(this.api.lang.getText("INVENTORY_LEVEL_SORT"),this,this.sortInventory,["_itemLevel"]);
         _loc3_.addItem(this.api.lang.getText("INVENTORY_POD_SORT"),this,this.sortInventory,["_itemWeight"]);
         _loc3_.addItem(this.api.lang.getText("INVENTORY_QTY_SORT"),this,this.sortInventory,["_nQuantity"]);
         _loc3_.addItem(this.api.lang.getText("INVENTORY_FAVORITE_SORT"),this,this.sortInventory,["_itemFavorite"]);
         if(this._bCanTransfer)
         {
            _loc3_.addItem(this.api.lang.getText("INVENTORY_TRANSFER_EXISTING"),this,this.transferAll,[true]);
            _loc3_.addItem(this.api.lang.getText("INVENTORY_TRANSFER_ALL"),this,this.transferAll,[false]);
         }
         _loc3_.show(_root._xmouse,_root._ymouse);
         return undefined;
      }
      if(oEvent.target != this._btnSelectedFilterButton)
      {
         this._btnSelectedFilterButton.selected = false;
         this._btnSelectedFilterButton = oEvent.target;
         this._nCurrentFilterID = this.getFilterOf(oEvent.target);
         this._isSearch.close();
         this.updateData();
      }
      else
      {
         oEvent.target.selected = true;
      }
   }
   function getFilterOf(btn)
   {
      var i = 0;
      while(i < FILTER_BUTTONS.length)
      {
         if(this[FILTER_BUTTONS[i]] == btn)
         {
            return i;
         }
         i = i + 1;
      }
      return undefined;
   }
   function itemSelected(oEvent)
   {
      var _loc0_;
      if((_loc0_ = oEvent.target._name) === "_cbTypes")
      {
         this._nSelectedTypeID = this._cbTypes.selectedItem.id;
         this.api.datacenter.Basics[this.getTypeKey()] = this._nSelectedTypeID;
         this.updateData();
      }
   }
   function over(oEvent)
   {
      var sText;
      if(oEvent.target == this._btnMoreChoice)
      {
         sText = this.api.lang.getText(!this._bCanTransfer ? "SEARCH_AND_SORT" : "SORT_AND_TRANSFER");
      }
      else
      {
         sText = dofus.graphics.gapi.controls.inventory.ItemFilter.getLabel(this.api,FILTERS[this.getFilterOf(oEvent.target)]);
      }
      this.api.ui.showTooltip(sText,oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
