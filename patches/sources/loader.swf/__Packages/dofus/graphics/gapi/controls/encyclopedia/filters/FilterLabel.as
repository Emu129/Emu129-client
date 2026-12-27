// Titre d'un groupe de filtres
class dofus.graphics.gapi.controls.encyclopedia.filters.FilterLabel extends dofus.graphics.gapi.controls.encyclopedia.filters.Filter
{
   var _lblText;
   var _sText;
   function FilterLabel()
   {
      super();
   }
   function initData()
   {
      this._lblText.text = this.api.lang.getText(this._sText);
   }
}
