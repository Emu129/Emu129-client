// Recherche par nom, sans tenir compte des accents ni des majuscules
class dofus.graphics.gapi.controls.encyclopedia.filters.FilterSearch extends dofus.graphics.gapi.controls.encyclopedia.filters.Filter
{
   var _tiSearch;
   var _sQuery = "";
   static var MIN_CHARACTERS = 3;
   function FilterSearch()
   {
      super();
   }
   function initData()
   {
      this._tiSearch.restrict = dofus.graphics.gapi.controls.inventory.ItemSearch.ALLOWED_CHARACTERS;
      this.createPlaceholder(this._tiSearch,ank.utils.PatternDecoder.combine(this.api.lang.getText("SEARCH_MINIMUM_CHARACTERS",[MIN_CHARACTERS]),null,false));
   }
   function get isActive()
   {
      return this._sQuery.length >= MIN_CHARACTERS;
   }
   function accepts(oEntry)
   {
      return !this.isActive || oEntry.searchName.indexOf(this._sQuery) != -1;
   }
   function reset()
   {
      this._tiSearch.text = "";
      this._sQuery = "";
      this.updatePlaceholder(this._tiSearch);
   }
   function change(oEvent)
   {
      this.updatePlaceholder(this._tiSearch);
      var sQuery = dofus.utils.TextSearch.normalize(this._tiSearch.text);
      if(sQuery == this._sQuery)
      {
         return undefined;
      }
      var bWasActive = this.isActive;
      this._sQuery = sQuery;
      if(bWasActive || this.isActive)
      {
         this._mcFilterList.removeTag();
         this.notifyChange();
      }
   }
}
