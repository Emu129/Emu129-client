// Fenêtre d'une note personnelle, comme dans Dofus Retro (EMU129-144)
class dofus.graphics.gapi.ui.EditSocialNote extends ank.gapi.ui.FlyWindow
{
   var contact;
   static var CLASS_NAME = "EditSocialNote";
   static var MAX_CHARS = 50;
   static var ALLOWED_CHARS = "a-zA-Z0-9!?_ ÑñÓóÍíÚúÁáàâäéèêëîïôöùûüÿçæœÀÂÄÇÉÈÊËÎÏÔÖÙÛÜŸŒÆÃãÕõẞß";
   function EditSocialNote()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this.gapi.getUIComponent("Banner").chatAutoFocus = false;
   }
   function destroy()
   {
      this.gapi.getUIComponent("Banner").chatAutoFocus = true;
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function initWindowContent()
   {
      var mcContent = this._winBackground.content;
      mcContent._txtNote.maxChars = MAX_CHARS;
      mcContent._txtNote._tText.restrict = ALLOWED_CHARS;
      if(this.contact.note != undefined)
      {
         mcContent._txtNote.text = this.contact.note;
      }
      mcContent._btnCancel.label = this.api.lang.getText("CANCEL_SMALL");
      mcContent._btnSave.label = this.api.lang.getText("SAVE");
      mcContent._btnCancel.addEventListener("click",this);
      mcContent._btnSave.addEventListener("click",this);
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
      Selection.setFocus(mcContent._txtNote._tText);
   }
   function onShortcut(sShortcut)
   {
      if(sShortcut == "ACCEPT_CURRENT_DIALOG")
      {
         this.click({target:this._winBackground.content._btnSave});
         return false;
      }
      // L'espace de la note ne passe pas le tour
      return sShortcut != "NEXTTURN";
   }
   function click(oEvent)
   {
      if(oEvent.target._name == "_btnSave")
      {
         var sNote = this._winBackground.content._txtNote.text.split("\r").join(" ");
         this.dispatchEvent({type:"save",text:sNote});
      }
      this.unloadThis();
   }
}
