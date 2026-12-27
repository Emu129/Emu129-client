// Onglet Bestiaire de l'encyclopédie (EMU129-147) : les monstres qu'on peut rencontrer
class dofus.graphics.gapi.controls.encyclopedia.BestiaryTab extends dofus.graphics.gapi.controls.encyclopedia.BaseTab
{
   var _dgMonsters;
   // Territoire à montrer d'abord. Celui du joueur est oublié s'il n'a aucun monstre.
   var _nSubareaID;
   var _bPlayerSubarea;
   static var CLASS_NAME = "EncyclopediaBestiary";
   static var CATEGORY_BOSS = 1;
   static var CATEGORY_ARCHMONSTER = 78;
   static var _aEntries;
   static var _nHighestLevel = 1;
   function BestiaryTab()
   {
      super();
   }
   function init()
   {
      super.init(CLASS_NAME);
   }
   function getGrid()
   {
      return this._dgMonsters;
   }
   function getEntries()
   {
      if(_aEntries == undefined)
      {
         _aEntries = [];
         for(var k in dofus.utils.BestiaryData.getMonsters())
         {
            var oEntry = createEntry(Number(k));
            if(oEntry != undefined)
            {
               _nHighestLevel = Math.max(_nHighestLevel,oEntry.maxLevel);
               _aEntries.push(oEntry);
            }
         }
         _aEntries.sortOn("searchName");
      }
      return _aEntries;
   }
   static function createEntry(nMonsterID)
   {
      var oLang = _global.API.lang;
      var oText = oLang.getMonstersText(nMonsterID);
      var aGrades = dofus.utils.BestiaryData.getGrades(nMonsterID);
      if(oText == undefined || aGrades.length == 0)
      {
         return undefined;
      }
      var nMin = aGrades[0].level;
      var nMax = nMin;
      var i = 1;
      while(i < aGrades.length)
      {
         nMin = Math.min(nMin,aGrades[i].level);
         nMax = Math.max(nMax,aGrades[i].level);
         i = i + 1;
      }
      var bBoss = oText.d == true || oText.b == CATEGORY_BOSS;
      var bArchmonster = oText.b == CATEGORY_ARCHMONSTER;
      var aSubareas = dofus.utils.BestiaryData.getSubareas(nMonsterID);
      return {id:nMonsterID,isMonster:true,name:oText.n,searchName:dofus.utils.TextSearch.normalize(oText.n),gfxID:oText.g,category:oText.b,categoryName:oLang.getMonstersRaceText(oText.b).n,minLevel:nMin,maxLevel:nMax,levelText:(nMin != nMax ? nMin + " " + oLang.getText("TO_RANGE") + " " + nMax : String(nMin)),basic:!bBoss && !bArchmonster,boss:bBoss,archmonster:bArchmonster,subareas:aSubareas,areas:getAreas(aSubareas)};
   }
   static function getAreas(aSubareas)
   {
      var aAreas = [];
      var i = 0;
      while(i < aSubareas.length)
      {
         aAreas.push(Number(_global.API.lang.getMapSubAreaText(aSubareas[i]).a));
         i = i + 1;
      }
      return aAreas;
   }
   function initTexts()
   {
      this._dgMonsters.columnsNames = ["",this.api.lang.getText("NAME_BIG"),this.api.lang.getText("LOOT"),this.api.lang.getText("LEVEL")];
   }
   function getCountText()
   {
      return this.api.lang.getText("MONSTER");
   }
   function getSheetSymbol(oEntry)
   {
      return "EncyclopediaMonsterSheet";
   }
   function initFilters()
   {
      var aEntries = this.getEntries();
      var bArchmonsters = false;
      var bSearchedArchmonster = false;
      var i = 0;
      while(i < aEntries.length)
      {
         bArchmonsters = bArchmonsters || aEntries[i].archmonster;
         i = i + 1;
      }
      i = 0;
      while(i < this._aSearchedIDs.length)
      {
         bSearchedArchmonster = bSearchedArchmonster || this.api.lang.getMonstersText(this._aSearchedIDs[i]).b == CATEGORY_ARCHMONSTER;
         i = i + 1;
      }
      var mcList = this._filtersList;
      mcList.addFilter("FilterLabel",{_sText:"MONSTER_TITLE"});
      mcList.addFilter("FilterSearch",{});
      mcList.addFilter("FilterInterval",{_nHighest:_nHighestLevel});
      mcList.addFilter("FilterLabel",{_sText:"AREA"});
      mcList.addFilter("FilterCategory",{_sProperty:"areas",_aChoices:this.getAreaChoices(aEntries)});
      mcList.addFilter("FilterLabel",{_sText:"MONSTER_FAMILY"});
      mcList.addFilter("FilterCategory",{_sProperty:"category",_aChoices:this.getFamilyChoices(aEntries)});
      mcList.addFilter("FilterLabel",{_sText:"MONSTER_CATEGORY"});
      mcList.addFilter("FilterCheck",{_sText:"MONSTERS",_sProperty:"basic",_bDefault:true});
      mcList.addFilter("FilterCheck",{_sText:"DUNGEON_GUARDIANS",_sProperty:"boss",_bDefault:true});
      if(bArchmonsters)
      {
         mcList.addFilter("FilterCheck",{_sText:"ARCHMONSTERS",_sProperty:"archmonster",_bDefault:false,_bChecked:bSearchedArchmonster});
      }
   }
   function getAreaChoices(aEntries)
   {
      var oKnown = {};
      var aChoices = [];
      var i = 0;
      while(i < aEntries.length)
      {
         var aAreas = aEntries[i].areas;
         var j = 0;
         while(j < aAreas.length)
         {
            if(oKnown[aAreas[j]] == undefined)
            {
               oKnown[aAreas[j]] = true;
               aChoices.push({label:this.api.lang.getMapAreaText(aAreas[j]).n,id:aAreas[j]});
            }
            j = j + 1;
         }
         i = i + 1;
      }
      return aChoices;
   }
   function getFamilyChoices(aEntries)
   {
      var oKnown = {};
      var aChoices = [];
      var i = 0;
      while(i < aEntries.length)
      {
         var nCategory = aEntries[i].category;
         if(oKnown[nCategory] == undefined && nCategory != CATEGORY_BOSS && nCategory != CATEGORY_ARCHMONSTER)
         {
            oKnown[nCategory] = true;
            aChoices.push({label:aEntries[i].categoryName,id:nCategory});
         }
         i = i + 1;
      }
      return aChoices;
   }
   function initTag()
   {
      super.initTag();
      if(this._aSearchedIDs.length > 0 || this._nSubareaID == undefined)
      {
         return undefined;
      }
      if(this._bPlayerSubarea && !this.hasMonsters(this._nSubareaID))
      {
         return undefined;
      }
      this._filtersList.setTag(this.api.lang.getMapSubAreaName(this._nSubareaID),"subareas",[this._nSubareaID]);
   }
   function hasMonsters(nSubareaID)
   {
      var aEntries = this.getEntries();
      var i = 0;
      while(i < aEntries.length)
      {
         var aSubareas = aEntries[i].subareas;
         var j = 0;
         while(j < aSubareas.length)
         {
            if(aSubareas[j] == nSubareaID)
            {
               return true;
            }
            j = j + 1;
         }
         i = i + 1;
      }
      return false;
   }
}
