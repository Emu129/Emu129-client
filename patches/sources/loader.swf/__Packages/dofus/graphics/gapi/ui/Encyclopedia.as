// Encyclopédie de Dofus Retro (EMU129-147) : cinq onglets, leurs filtres, et la fiche de chaque objet ou monstre
class dofus.graphics.gapi.ui.Encyclopedia extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var addToQueue;
   var _btnClose;
   var _btnResetFilters;
   var _filtersList;
   var _lblFilters;
   var _mcPlacer;
   var _mcTab;
   var _winBg;
   var _aSearchedIDs;
   var _nSubareaID;
   var _sCurrentTab = "Bestiary";
   static var CLASS_NAME = "Encyclopedia";
   static var TABS = ["Bestiary","Equipments","Consumables","Ressources","Ceremonial"];
   static var TAB_DEPTH = 1000;
   function Encyclopedia()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function destroy()
   {
      this._filtersList.closeAll();
      this.gapi.hideTooltip();
   }
   function callClose()
   {
      if(!this._mcTab.closeSheet())
      {
         this.unloadThis();
      }
      return true;
   }
   function createChildren()
   {
      if(this._aSearchedIDs == undefined && this._sCurrentTab == "Bestiary" && this.api.datacenter.Game.isFight)
      {
         this._aSearchedIDs = this.getFightMonsters();
      }
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.setCurrentTab,params:[this._sCurrentTab,this._aSearchedIDs,this._nSubareaID]});
   }
   function initTexts()
   {
      this._winBg.title = this.api.lang.getText("ENCYCLOPEDIA");
      this._lblFilters.text = this.api.lang.getText("HINTS_FILTER");
      var i = 0;
      while(i < TABS.length)
      {
         this["_btnTab" + TABS[i]].label = this.api.lang.getText("ENCYCLOPEDIA_" + TABS[i].toUpperCase());
         i = i + 1;
      }
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnResetFilters.addEventListener("click",this);
      this._btnResetFilters.addEventListener("over",this);
      this._btnResetFilters.addEventListener("out",this);
      var i = 0;
      while(i < TABS.length)
      {
         this["_btnTab" + TABS[i]].addEventListener("click",this);
         i = i + 1;
      }
   }
   // En combat, l'encyclopédie s'ouvre sur ses monstres
   function getFightMonsters()
   {
      var oSprites = this.api.datacenter.Sprites.getItems();
      var aIDs = [];
      for(var k in oSprites)
      {
         if(oSprites[k] instanceof dofus.datacenter.Monster)
         {
            aIDs.push(oSprites[k]._nNameID);
         }
      }
      return aIDs.length > 0 ? aIDs : undefined;
   }
   function setCurrentTab(sTab, aSearchedIDs, nSubareaID)
   {
      this._sCurrentTab = sTab;
      var i = 0;
      while(i < TABS.length)
      {
         this["_btnTab" + TABS[i]].selected = TABS[i] != sTab;
         this["_btnTab" + TABS[i]].enabled = TABS[i] != sTab;
         i = i + 1;
      }
      this._filtersList.removeAll();
      this._mcTab.removeMovieClip();
      this.gapi.hideTooltip();
      var oParams = {_x:this._mcPlacer._x,_y:this._mcPlacer._y,_filtersList:this._filtersList,_aSearchedIDs:aSearchedIDs};
      var sSymbol = "EncyclopediaBestiary";
      if(sTab == "Bestiary")
      {
         oParams._bPlayerSubarea = nSubareaID == undefined;
         oParams._nSubareaID = nSubareaID == undefined ? this.api.datacenter.Map.subarea : nSubareaID;
      }
      else
      {
         oParams._sKind = sTab;
         sSymbol = dofus.graphics.gapi.controls.encyclopedia.ItemsTab.isEquipmentKind(sTab) ? "EncyclopediaEquipments" : "EncyclopediaResources";
      }
      this.attachMovie(sSymbol,"_mcTab",TAB_DEPTH,oParams);
   }
   // Clic droit : l'objet d'une ligne. Les monstres et les butins sont déjà ce que le menu attend.
   function getRowContent(oEntry)
   {
      return oEntry.searchName == undefined || oEntry.isMonster ? oEntry : new dofus.datacenter.Item(0,oEntry.id,1);
   }
   static function showMonsterMenu(nMonsterID)
   {
      var oApi = _global.API;
      var oMenu = oApi.ui.createPopupMenu();
      oMenu.addStaticItem(oApi.lang.getMonstersText(nMonsterID).n);
      oMenu.addItem(oApi.lang.getText("CLICK_TO_INSERT"),oApi.kernel.GameManager,oApi.kernel.GameManager.insertMonsterInChat,[nMonsterID]);
      oMenu.show(_root._xmouse,_root._ymouse);
   }
   static function open(sTab, aSearchedIDs, nSubareaID)
   {
      var oUI = _global.API.ui;
      // La carte du monde couvre la fenêtre de l'encyclopédie
      oUI.unloadUIComponent("MapExplorer");
      var mcWindow = oUI.getUIComponent("Encyclopedia");
      if(mcWindow != undefined)
      {
         mcWindow.setCurrentTab(sTab,aSearchedIDs,nSubareaID);
      }
      else
      {
         oUI.loadUIAutoHideComponent("Encyclopedia","Encyclopedia",{_sCurrentTab:sTab,_aSearchedIDs:aSearchedIDs,_nSubareaID:nSubareaID},{bStayIfPresent:true});
      }
   }
   static function openForItem(nItemID)
   {
      open(dofus.graphics.gapi.controls.encyclopedia.ItemsTab.getKindOfItem(nItemID),[nItemID]);
   }
   // Les monstres qui laissent cet objet
   static function openForDrop(nItemID)
   {
      open("Bestiary",dofus.utils.BestiaryData.getOwners(nItemID));
   }
   static function openForMonsters(aMonsterIDs)
   {
      open("Bestiary",aMonsterIDs);
   }
   static function openForSubarea(nSubareaID)
   {
      open("Bestiary",undefined,nSubareaID);
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnClose:
            this.unloadThis();
            return;
         case this._btnResetFilters:
            this._filtersList.resetAll();
            return;
         default:
            this.setCurrentTab(oEvent.target._name.substr("_btnTab".length));
            return;
      }
   }
   function over(oEvent)
   {
      this.gapi.showTooltip(this.api.lang.getText("FILTER_RESET"),this._btnResetFilters,-20);
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
