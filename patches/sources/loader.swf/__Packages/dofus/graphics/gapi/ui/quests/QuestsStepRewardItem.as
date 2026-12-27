class dofus.graphics.gapi.ui.quests.QuestsStepRewardItem extends ank.gapi.core.UIBasicComponent
{
   var _lblName;
   var _ldrIcon;
   var _mcList;
   var _oItem;
   function QuestsStepRewardItem()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      if(bUsed)
      {
         this._oItem = oItem;
         this._lblName.text = oItem.label;
         // Sans quoi l'image de l'étape précédente reste affichée (EMU129-148)
         this._ldrIcon.forceReload = true;
         this._ldrIcon.contentPath = oItem.iconFile;
      }
      else if(this._lblName.text != undefined)
      {
         this._lblName.text = "";
         this._ldrIcon.contentPath = "";
      }
   }
}
