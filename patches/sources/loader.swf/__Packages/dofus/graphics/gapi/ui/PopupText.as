// Petite fenêtre de saisie d'un texte court, comme dans Dofus Retro (EMU129-144)
class dofus.graphics.gapi.ui.PopupText extends dofus.graphics.gapi.ui.PopupHexa
{
   var maxChars = 20;
   var restrict = "a-z A-Z";
   static var CLASS_NAME = "PopupText";
   function PopupText()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function initWindowContent()
   {
      var mcContent = this._winBackground.content;
      mcContent._btnOk.addEventListener("click",this);
      mcContent._tiInput.restrict = this.restrict;
      mcContent._tiInput.maxChars = this.maxChars;
      mcContent._tiInput.text = this._nValue;
      mcContent._tiInput.setFocus();
   }
   function validate()
   {
      this.api.kernel.KeyManager.removeShortcutsListener(this);
      this.dispatchEvent({type:"validate",value:this._winBackground.content._tiInput.text,params:this._oParams});
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
}
