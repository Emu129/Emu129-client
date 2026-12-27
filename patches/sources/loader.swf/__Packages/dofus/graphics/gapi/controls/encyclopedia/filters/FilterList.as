// Colonne de filtres de l'encyclopédie (EMU129-147). L'onglet ouvert la remplit et y est prévenu par refreshEntries().
class dofus.graphics.gapi.controls.encyclopedia.filters.FilterList extends ank.gapi.core.UIBasicComponent
{
   var _aFilters;
   var _mcTab;
   var _mcTag;
   static var TOP = -2;
   static var OVERLAP = 2;
   function FilterList()
   {
      super();
   }
   function init()
   {
      super.init(false);
      this._aFilters = [];
   }
   function set tab(mcTab)
   {
      this._mcTab = mcTab;
   }
   function addFilter(sSymbol, oParams)
   {
      oParams._mcFilterList = this;
      var nDepth = this.getNextHighestDepth();
      this.attachMovie(sSymbol,"_mcFilter" + nDepth,nDepth,oParams);
      var mcFilter = this["_mcFilter" + nDepth];
      this._aFilters.push(mcFilter);
      this.placeFilters();
      return mcFilter;
   }
   function setTag(sLabel, sProperty, aValues)
   {
      this.removeTag();
      this._mcTag = this.addFilter("FilterTag",{_sLabel:sLabel,_sProperty:sProperty,_aValues:aValues});
   }
   function removeTag()
   {
      var i = 0;
      while(i < this._aFilters.length)
      {
         if(this._aFilters[i] == this._mcTag)
         {
            this._aFilters.splice(i,1);
            break;
         }
         i = i + 1;
      }
      this._mcTag.removeMovieClip();
      delete this._mcTag;
   }
   function placeFilters()
   {
      var nY = TOP;
      var i = 0;
      while(i < this._aFilters.length)
      {
         this._aFilters[i]._y = nY;
         nY += this._aFilters[i].height - OVERLAP;
         i = i + 1;
      }
   }
   function removeAll()
   {
      this.closeAll();
      var i = 0;
      while(i < this._aFilters.length)
      {
         this._aFilters[i].removeMovieClip();
         i = i + 1;
      }
      this._aFilters = [];
      delete this._mcTag;
   }
   function closeAll()
   {
      var i = 0;
      while(i < this._aFilters.length)
      {
         this._aFilters[i].close();
         i = i + 1;
      }
   }
   function resetAll()
   {
      this.removeTag();
      var i = 0;
      while(i < this._aFilters.length)
      {
         this._aFilters[i].reset();
         i = i + 1;
      }
      this._mcTab.refreshEntries();
   }
   // Les éléments que tous les filtres acceptent
   function filter(aEntries)
   {
      var eaResult = new ank.utils.ExtendedArray();
      var nFilters = this._aFilters.length;
      var i = 0;
      while(i < aEntries.length)
      {
         var j = 0;
         while(j < nFilters && this._aFilters[j].accepts(aEntries[i]))
         {
            j = j + 1;
         }
         if(j == nFilters)
         {
            eaResult.push(aEntries[i]);
         }
         i = i + 1;
      }
      return eaResult;
   }
   function onFilterChanged(mcFilter)
   {
      this._mcTab.refreshEntries();
   }
}
