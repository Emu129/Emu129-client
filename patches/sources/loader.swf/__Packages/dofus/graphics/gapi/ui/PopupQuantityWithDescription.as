// Fenêtre de quantité de Dofus Retro, avec un texte qui suit la quantité tapée. Le texte vient de l'objet
// « describer » : describeQuantity(quantité, params).
class dofus.graphics.gapi.ui.PopupQuantityWithDescription extends dofus.graphics.gapi.ui.PopupQuantity
{
   var _nMax;
   var _nMin;
   var _nValue;
   var _oDescriber;
   var _oParams;
   var _winBackground;
   var dispatchEvent;
   var unloadThis;
   static var CLASS_NAME = "PopupQuantityWithDescription";
   function PopupQuantityWithDescription()
   {
      super();
   }
   function set describer(oDescriber)
   {
      this._oDescriber = oDescriber;
   }
   function initWindowContent()
   {
      super.initWindowContent();
      this.refreshDescription();
   }
   function refreshDescription()
   {
      this._winBackground.content._txtDescription.text = this._oDescriber.describeQuantity(this._nValue,this._oParams);
   }
   function change()
   {
      super.change();
      this.refreshDescription();
   }
}
