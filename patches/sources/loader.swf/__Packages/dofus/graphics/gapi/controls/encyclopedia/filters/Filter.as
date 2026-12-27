// Un filtre de l'encyclopédie (EMU129-147). Il retient les éléments qu'il accepte et prévient sa liste quand il change.
class dofus.graphics.gapi.controls.encyclopedia.filters.Filter extends ank.gapi.core.UIBasicComponent
{
   var addToQueue;
   var _mcFilterList;
   // Texte en attente du champ : la première frappe le cache
   static var PLACEHOLDER_HEIGHT = 16;
   function Filter()
   {
      super();
   }
   function get api()
   {
      return _global.API;
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.addListeners});
   }
   function initData()
   {
   }
   function addListeners()
   {
   }
   function accepts(oEntry)
   {
      return true;
   }
   function reset()
   {
   }
   // Ferme ce que le filtre a ouvert au-dessus de la fenêtre
   function close()
   {
   }
   function notifyChange()
   {
      this._mcFilterList.onFilterChanged(this);
   }
   function createPlaceholder(tiField, sText)
   {
      var sName = "_lblPlaceholder" + tiField._name;
      this.attachMovie("Label",sName,this.getNextHighestDepth(),{_x:tiField._x,_y:tiField._y,styleName:"GreyLeftSmallLabel"});
      this[sName].setSize(tiField.width,PLACEHOLDER_HEIGHT);
      this[sName].text = sText;
      tiField.addEventListener("change",this);
      this.updatePlaceholder(tiField);
   }
   function updatePlaceholder(tiField)
   {
      this["_lblPlaceholder" + tiField._name]._visible = tiField.text.length == 0;
   }
}
