// Ligne d'une monture dans l'étable : image à ses couleurs, sexe, nom, niveau, et l'œuf d'une nouveau-née
// (Dofus Retro, EMU129-145)
class dofus.graphics.gapi.ui.mountstorage.MountStorageMountItem extends ank.gapi.core.UIBasicComponent
{
   var _lblLevel;
   var _lblName;
   var _ldrIcon;
   var _ldrNewMount;
   var _mcSexMan;
   var _mcSexWoman;
   var _oItem;
   var list;
   var row;
   function MountStorageMountItem()
   {
      super();
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      this._oItem = !bUsed ? undefined : oItem;
      this._lblName.text = !bUsed ? "" : oItem.name;
      this._lblLevel.text = !bUsed ? "" : String(oItem.level);
      this._ldrNewMount.contentPath = bUsed && oItem.newBorn ? "OeufCasse" : "";
      this._ldrIcon.contentPath = !bUsed ? "" : oItem.iconFile;
      this._mcSexMan._visible = bUsed && !oItem.sex;
      this._mcSexWoman._visible = bUsed && oItem.sex == true;
   }
   function init()
   {
      super.init(false);
      this._mcSexMan._visible = false;
      this._mcSexWoman._visible = false;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._ldrIcon.addEventListener("complete",this);
      if(this._oItem != undefined)
      {
         this.setValue(true,undefined,this._oItem);
      }
   }
   function complete(oEvent)
   {
      this._oItem.paint(this._ldrIcon.content);
   }
}
