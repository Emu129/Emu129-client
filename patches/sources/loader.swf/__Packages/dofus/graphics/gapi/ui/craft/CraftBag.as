// Le sac d'une fenêtre d'atelier, comme dans Dofus Retro (EMU129-143) : filtres, liste des types, recherche, kamas et
// bulles des objets. La fenêtre garde ses boutons et sa grille ; elle est prévenue par updateData() quand il faut
// remontrer le sac.
class dofus.graphics.gapi.ui.craft.CraftBag
{
   var _btnSelected;
   var _lblPlaceholder;
   var _mcOwner;
   var _nSelectedTypeID;
   var _oApi;
   var _sOwnerName;
   var _sQuery;
   static var FILTER_BUTTONS = {_btnFilterEquipement:"equipement",_btnFilterNonEquipement:"nonequipement",_btnFilterRessoureces:"resources",_btnFilterSoul:"soul",_btnFilterRunes:"runes"};
   // Faux type : seulement ce qui sert à une recette de l'atelier
   static var TYPE_ONLY_USEFUL = 10000;
   function CraftBag(mcOwner, oApi, sOwnerName, sDefaultButton)
   {
      this._mcOwner = mcOwner;
      this._oApi = oApi;
      this._sOwnerName = sOwnerName;
      this._sQuery = "";
      this._nSelectedTypeID = 0;
      this._btnSelected = mcOwner[sDefaultButton];
      // Les cartes à jouer du Retro n'existent pas en 1.29
      mcOwner._btnFilterCards._visible = false;
      mcOwner._srSearch._visible = false;
      mcOwner._tiSearch._visible = false;
      mcOwner._tiSearch.restrict = dofus.graphics.gapi.controls.inventory.ItemSearch.ALLOWED_CHARACTERS;
      mcOwner.attachMovie("Label","_lblSearchPlaceholder",mcOwner.getNextHighestDepth(),{_x:mcOwner._tiSearch._x,_y:mcOwner._tiSearch._y + 2,styleName:"GreyLeftSmallLabel"});
      this._lblPlaceholder = mcOwner._lblSearchPlaceholder;
      this._lblPlaceholder.setSize(mcOwner._tiSearch._width,18);
      this._lblPlaceholder._visible = false;
   }
   // À appeler quand la fenêtre ajoute ses écouteurs
   function addListeners()
   {
      for(var sName in FILTER_BUTTONS)
      {
         this._mcOwner[sName].selected = this._mcOwner[sName] == this._btnSelected;
         this.listen(this._mcOwner[sName],["click","over","out"]);
      }
      this.listen(this._mcOwner._btnSearch,["click","over","out"]);
      this.listen(this._mcOwner._tiSearch,["change"]);
      this.listen(this._mcOwner._cbTypes,["itemSelected"]);
      this._lblPlaceholder.text = this._oApi.lang.getText("NAME_MINIMUM_CHARACTERS",[dofus.graphics.gapi.controls.inventory.ItemSearch.MIN_CHARACTERS]);
      this._oApi.datacenter.Player.addEventListener("kamaChanged",this);
      this.kamaChanged({value:this._oApi.datacenter.Player.Kama});
   }
   // Les bulles des objets d'une grille, avec leurs effets
   function addItemTooltips(cgItems)
   {
      this.listen(cgItems,["overItem","outItem"]);
   }
   function listen(mcSource, aEvents)
   {
      var i = 0;
      while(i < aEvents.length)
      {
         mcSource.addEventListener(aEvents[i],this);
         i = i + 1;
      }
   }
   // À appeler quand la fenêtre se ferme
   function destroy()
   {
      this._oApi.datacenter.Player.removeEventListener("kamaChanged",this);
   }
   function setVisible(bVisible)
   {
      this.closeSearch();
      for(var sName in FILTER_BUTTONS)
      {
         this._mcOwner[sName]._visible = bVisible;
      }
      this._mcOwner._btnSearch._visible = bVisible;
      this._mcOwner._cbTypes._visible = bVisible;
   }
   function get isSearching()
   {
      return this._mcOwner._tiSearch._visible == true;
   }
   function get memoryKey()
   {
      return this._sOwnerName + "_subfilter_" + this._btnSelected._name;
   }
   // Les objets du sac à montrer. fnUseful, facultative, dit si un objet sert à une recette de l'atelier.
   function filter(eaItems, fnUseful)
   {
      var nRemembered = this._oApi.datacenter.Basics[this.memoryKey];
      this._nSelectedTypeID = nRemembered == undefined || this.isSearching ? 0 : nRemembered;
      var eaShown = new ank.utils.ExtendedArray();
      var eaTypes = new ank.utils.ExtendedArray();
      var oKnownTypes = new Object();
      var sFilter = FILTER_BUTTONS[this._btnSelected._name];
      var bSearch = this._sQuery.length >= dofus.graphics.gapi.controls.inventory.ItemSearch.MIN_CHARACTERS;
      for(var k in eaItems)
      {
         var oItem = eaItems[k];
         if(oItem.position == -1 && dofus.graphics.gapi.controls.inventory.ItemFilter.accepts(sFilter,oItem) && (!bSearch || oItem.searchText.indexOf(this._sQuery) != -1))
         {
            if(this._nSelectedTypeID == 0 || oItem.type == this._nSelectedTypeID || this._nSelectedTypeID == TYPE_ONLY_USEFUL && fnUseful.call(this._mcOwner,oItem))
            {
               eaShown.push(oItem);
            }
            if(oKnownTypes[oItem.type] != true)
            {
               eaTypes.push({label:this._oApi.lang.getItemTypeText(oItem.type).n,id:oItem.type});
               oKnownTypes[oItem.type] = true;
            }
         }
      }
      eaTypes.sortOn("label");
      if(fnUseful != undefined)
      {
         eaTypes.splice(0,0,{label:this._oApi.lang.getText("TYPE_FILTER_ONLY_USEFUL"),id:TYPE_ONLY_USEFUL});
      }
      eaTypes.splice(0,0,{label:this._oApi.lang.getText("WITHOUT_TYPE_FILTER"),id:0});
      this._mcOwner._cbTypes.dataProvider = eaTypes;
      this.selectType();
      return eaShown;
   }
   function selectType()
   {
      var eaTypes = this._mcOwner._cbTypes.dataProvider;
      var i = 0;
      while(i < eaTypes.length)
      {
         if(eaTypes[i].id == this._nSelectedTypeID)
         {
            this._mcOwner._cbTypes.selectedIndex = i;
            return undefined;
         }
         i = i + 1;
      }
      this._nSelectedTypeID = 0;
      this._mcOwner._cbTypes.selectedIndex = 0;
   }
   function setSearching(bSearching)
   {
      this._sQuery = "";
      this._mcOwner._srSearch._visible = bSearching;
      this._mcOwner._tiSearch._visible = bSearching;
      this._lblPlaceholder._visible = bSearching;
      this._mcOwner._cbTypes._visible = !bSearching;
      if(bSearching)
      {
         this._mcOwner._cbTypes.removeList();
         this._mcOwner._tiSearch.text = "";
         this._mcOwner._tiSearch.setFocus();
      }
      else if(this._mcOwner._tiSearch.focused)
      {
         Selection.setFocus(null);
      }
   }
   function closeSearch()
   {
      if(this.isSearching)
      {
         this._mcOwner._btnSearch.selected = false;
         this.setSearching(false);
      }
   }
   function click(oEvent)
   {
      if(oEvent.target == this._mcOwner._btnSearch)
      {
         this.setSearching(oEvent.target.selected);
      }
      else if(oEvent.target == this._btnSelected)
      {
         oEvent.target.selected = true;
         return undefined;
      }
      else
      {
         this._btnSelected.selected = false;
         this._btnSelected = oEvent.target;
         this.closeSearch();
      }
      this._mcOwner.updateData();
   }
   function change(oEvent)
   {
      var sText = this._mcOwner._tiSearch.text;
      this._lblPlaceholder._visible = this.isSearching && sText.length == 0;
      var sQuery = dofus.utils.TextSearch.normalize(sText);
      if(sQuery != this._sQuery)
      {
         this._sQuery = sQuery;
         this._mcOwner.updateData();
      }
   }
   function itemSelected(oEvent)
   {
      this._oApi.datacenter.Basics[this.memoryKey] = this._mcOwner._cbTypes.selectedItem.id;
      this._mcOwner.updateData();
   }
   function kamaChanged(oEvent)
   {
      this._mcOwner._lblKama.text = new ank.utils.ExtendedString(oEvent.value).addMiddleChar(this._oApi.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   function over(oEvent)
   {
      var sText = oEvent.target != this._mcOwner._btnSearch ? dofus.graphics.gapi.controls.inventory.ItemFilter.getLabel(this._oApi,FILTER_BUTTONS[oEvent.target._name]) : this._oApi.lang.getText("SEARCH");
      this._oApi.ui.showTooltip(sText,oEvent.target,-20);
   }
   function out(oEvent)
   {
      this._oApi.ui.hideTooltip();
   }
   function overItem(oEvent)
   {
      var oItem = oEvent.target.contentData;
      if(oItem != undefined)
      {
         this._oApi.ui.showTooltip(oItem.name,oEvent.target,-20,undefined,oItem.style + "ToolTip");
      }
   }
   function outItem(oEvent)
   {
      this._oApi.ui.hideTooltip();
   }
}
