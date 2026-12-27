// Un onglet de l'encyclopédie (EMU129-147) : des filtres, la grille de ce qu'ils acceptent, et la fiche d'une ligne.
class dofus.graphics.gapi.controls.encyclopedia.BaseTab extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var addToQueue;
   var _filtersList;
   var _lblCount;
   var _mcSheet;
   // Recherche ciblée : les numéros à montrer
   var _aSearchedIDs;
   static var SHEET_NAME = "_mcSheet";
   function BaseTab()
   {
      super();
   }
   function init(sClassName)
   {
      super.init(false,sClassName);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initFilters});
      this.addToQueue({object:this,method:this.initTag});
      this.addToQueue({object:this,method:this.refreshEntries});
   }
   function initTexts()
   {
   }
   function addListeners()
   {
      this.getGrid().addEventListener("itemSelected",this);
      this._filtersList.tab = this;
   }
   function initFilters()
   {
   }
   function initTag()
   {
      if(this._aSearchedIDs.length > 0)
      {
         this._filtersList.setTag(this.api.lang.getText("TARGETED_SEARCH"),"id",this._aSearchedIDs);
      }
   }
   function getGrid()
   {
      return undefined;
   }
   function getEntries()
   {
      return [];
   }
   // Texte à accorder avec le nombre d'éléments
   function getCountText()
   {
      return "";
   }
   function getSheetSymbol(oEntry)
   {
      return undefined;
   }
   function refreshEntries()
   {
      var eaEntries = this._filtersList.filter(this.getEntries());
      this.getGrid().dataProvider = eaEntries;
      this._lblCount.text = eaEntries.length + " " + ank.utils.PatternDecoder.combine(this.getCountText(),null,eaEntries.length < 2);
   }
   function showSheet(oEntry)
   {
      this._filtersList.closeAll();
      this._mcSheet.removeMovieClip();
      this.attachMovie(this.getSheetSymbol(oEntry),SHEET_NAME,this.getNextHighestDepth(),{_oData:oEntry});
   }
   // Échap ferme d'abord la fiche
   function closeSheet()
   {
      if(this._mcSheet == undefined)
      {
         return false;
      }
      this._mcSheet.close();
      return true;
   }
   function itemSelected(oEvent)
   {
      if(oEvent.row.item != undefined)
      {
         this.showSheet(oEvent.row.item);
      }
   }
}
