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
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function initWindowContent()
   {
      super.initWindowContent();
      this._winBackground.content._tiInput.addEventListener("change",this);
      this.refreshDescription();
   }
   // Quantité tapée, ramenée entre le minimum et le maximum
   function getQuantity()
   {
      var nQuantity = _global.parseInt(this._winBackground.content._tiInput.text,10);
      if(_global.isNaN(nQuantity))
      {
         return this._nMin;
      }
      return Math.max(this._nMin,Math.min(this._nMax,nQuantity));
   }
   function refreshDescription()
   {
      this._winBackground.content._txtDescription.text = this._oDescriber.describeQuantity(this._nValue,this._oParams);
   }
   function change()
   {
      var nQuantity = this.getQuantity();
      var tiInput = this._winBackground.content._tiInput;
      if(Number(tiInput.text) > this._nMax)
      {
         tiInput.text = String(this._nMax);
      }
      if(nQuantity == this._nValue)
      {
         return undefined;
      }
      this._nValue = nQuantity;
      this.refreshDescription();
   }
   function validate()
   {
      this.api.kernel.KeyManager.removeShortcutsListener(this);
      this.dispatchEvent({type:"validate",value:this.getQuantity(),params:this._oParams});
   }
}
