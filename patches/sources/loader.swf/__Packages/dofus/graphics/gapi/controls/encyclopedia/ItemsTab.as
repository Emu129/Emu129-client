// Onglets d'objets de l'encyclopédie (EMU129-147) : équipements, consommables, ressources et cosmétiques
class dofus.graphics.gapi.controls.encyclopedia.ItemsTab extends dofus.graphics.gapi.controls.encyclopedia.BaseTab
{
   var _dgItems;
   // Equipments, Consumables, Ressources ou Ceremonial
   var _sKind;
   static var CLASS_NAME = "EncyclopediaItems";
   static var TYPE_FOLLOWING_CHARACTER = 32;
   static var TYPE_FULL_SOUL_STONE = 85;
   static var TYPE_MOUNT = 97;
   static var SUPERTYPE_CONSUMABLE = 6;
   static var SUPERTYPE_RESOURCE = 9;
   static var SUPERTYPE_QUEST = 14;
   static var HIGHEST_EQUIPMENT_LEVEL = 200;
   static var _oEntries = {};
   static var _oHighestLevels = {};
   function ItemsTab()
   {
      super();
   }
   function init()
   {
      super.init(CLASS_NAME);
   }
   function getGrid()
   {
      return this._dgItems;
   }
   // Onglet d'un objet, ou undefined s'il n'est pas dans l'encyclopédie
   static function getKind(oUnic)
   {
      var nType = Number(oUnic.t);
      var oLang = _global.API.lang;
      var nSuperType = oLang.getItemTypeText(nType).t;
      var bEquipable = oLang.getSlotsFromSuperType(nSuperType)[0] != undefined;
      if(bEquipable && oUnic.ce == true)
      {
         return "Ceremonial";
      }
      if(bEquipable && nType != TYPE_FOLLOWING_CHARACTER || nType == TYPE_MOUNT)
      {
         return "Equipments";
      }
      if(nSuperType == SUPERTYPE_CONSUMABLE || nType == TYPE_FULL_SOUL_STONE)
      {
         return "Consumables";
      }
      return nSuperType == SUPERTYPE_RESOURCE || nSuperType == SUPERTYPE_QUEST ? "Ressources" : undefined;
   }
   static function getKindOfItem(nItemID)
   {
      return getKind(_global.API.lang.getItemUnicText(nItemID));
   }
   // La fiche d'équipement montre la panoplie ; celle des autres objets montre la recette
   static function isEquipmentKind(sKind)
   {
      return sKind == "Equipments" || sKind == "Ceremonial";
   }
   static function getSheetOfItem(nItemID)
   {
      return isEquipmentKind(getKindOfItem(nItemID)) ? "EncyclopediaEquipmentSheet" : "EncyclopediaResourceSheet";
   }
   // Les objets qui tombent dépendent du serveur de jeu
   static function forgetEntries()
   {
      _oEntries = {};
   }
   function getEntries()
   {
      if(_oEntries[this._sKind] == undefined)
      {
         var aUnics = this.api.lang.getItemUnics();
         var aEntries = [];
         var nHighest = 1;
         for(var k in aUnics)
         {
            if(getKind(aUnics[k]) == this._sKind)
            {
               var oEntry = createEntry(Number(k),aUnics[k]);
               nHighest = Math.max(nHighest,oEntry.level);
               aEntries.push(oEntry);
            }
         }
         aEntries.sortOn("searchName");
         _oEntries[this._sKind] = aEntries;
         _oHighestLevels[this._sKind] = isEquipmentKind(this._sKind) ? HIGHEST_EQUIPMENT_LEVEL : nHighest;
      }
      return _oEntries[this._sKind];
   }
   static function createEntry(nItemID, oUnic)
   {
      var oLang = _global.API.lang;
      return {id:nItemID,name:oUnic.n,searchName:dofus.utils.TextSearch.normalize(oUnic.n),gfxID:oUnic.g,category:oUnic.t,categoryName:oLang.getItemTypeText(oUnic.t).n,level:oUnic.l,minLevel:oUnic.l,maxLevel:oUnic.l,craftable:oLang.getCraftText(nItemID) != undefined,droppable:dofus.utils.BestiaryData.isDropped(nItemID),ethereal:oUnic.et == true,setID:oUnic.s,twoHanded:oUnic.tw == true,targetable:oUnic.ut != undefined};
   }
   function initTexts()
   {
      var aNames = ["",this.api.lang.getText("NAME_BIG"),this.api.lang.getText("LEVEL"),this.api.lang.getText("ITEM_TYPE")];
      if(isEquipmentKind(this._sKind))
      {
         aNames.push(this.api.lang.getText("TYPE"));
      }
      this._dgItems.columnsNames = aNames;
   }
   function getCountText()
   {
      return this.api.lang.getText("OBJECTS");
   }
   function getSheetSymbol(oEntry)
   {
      return isEquipmentKind(this._sKind) ? "EncyclopediaEquipmentSheet" : "EncyclopediaResourceSheet";
   }
   function initFilters()
   {
      var aEntries = this.getEntries();
      var mcList = this._filtersList;
      var nHighest = _oHighestLevels[this._sKind];
      var sTitle = "EQUIP_TITLE";
      switch(this._sKind)
      {
         case "Consumables":
            sTitle = "CONSUMABLE_TITLE";
            break;
         case "Ressources":
            sTitle = "RESSOURCE_TITLE";
            break;
         case "Ceremonial":
            sTitle = "CEREMONIAL_TITLE";
      }
      mcList.addFilter("FilterLabel",{_sText:sTitle});
      mcList.addFilter("FilterSearch",{});
      if(!isEquipmentKind(this._sKind))
      {
         mcList.addFilter("FilterInterval",{_nHighest:nHighest});
         mcList.addFilter("FilterLabel",{_sText:"ITEM_TYPE"});
         mcList.addFilter("FilterCategory",{_sProperty:"category",_aChoices:this.getTypeChoices(aEntries)});
         mcList.addFilter("FilterCheck",{_sText:"FILTER_CRAFTABLE",_sProperty:"craftable",_bOnlyThem:true});
         mcList.addFilter("FilterCheck",{_sText:"FILTER_DROPPABLE",_sProperty:"droppable",_bOnlyThem:true});
         return undefined;
      }
      // La liste s'ouvre sur ce que le joueur peut porter, sauf si l'on cherche un objet précis
      mcList.addFilter("FilterInterval",{_nHighest:nHighest,_nInitialMax:(this._aSearchedIDs.length > 0 ? nHighest : this.api.datacenter.Player.Level)});
      mcList.addFilter("FilterLabel",{_sText:(this._sKind != "Ceremonial" ? "EQUIP_CATEGORY" : "CEREMONIAL_CATEGORY")});
      mcList.addFilter("FilterCategory",{_sProperty:"category",_aChoices:this.getTypeChoices(aEntries)});
      if(this._sKind != "Ceremonial")
      {
         mcList.addFilter("FilterCheck",{_sText:"INCLUDE_ETHEREAL_WEAPON",_sProperty:"ethereal",_bChecked:this.isSearchingEthereal()});
         mcList.addFilter("FilterLabel",{_sText:"EQUIP_EFFECT"});
         mcList.addFilter("FilterStatistic",{_nDefault:dofus.managers.CharacteristicsManager.CHANCE});
         mcList.addFilter("FilterStatistic",{_nDefault:dofus.managers.CharacteristicsManager.INTELLIGENCE});
         mcList.addFilter("FilterStatistic",{_nDefault:dofus.managers.CharacteristicsManager.STRENGTH});
         mcList.addFilter("FilterStatistic",{_nDefault:dofus.managers.CharacteristicsManager.AGILITY});
      }
   }
   function isSearchingEthereal()
   {
      var i = 0;
      while(i < this._aSearchedIDs.length)
      {
         if(this.api.lang.getItemUnicText(this._aSearchedIDs[i]).et)
         {
            return true;
         }
         i = i + 1;
      }
      return false;
   }
   function getTypeChoices(aEntries)
   {
      var oKnown = {};
      var aChoices = [];
      var i = 0;
      while(i < aEntries.length)
      {
         var nCategory = aEntries[i].category;
         if(oKnown[nCategory] == undefined)
         {
            oKnown[nCategory] = true;
            aChoices.push({label:aEntries[i].categoryName,id:nCategory});
         }
         i = i + 1;
      }
      return aChoices;
   }
}
