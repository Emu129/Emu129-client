class dofus.graphics.gapi.ui.title.TitleItem extends ank.gapi.core.UIBasicComponent
{
   // Ligne de la liste des titres, reprise de la fenêtre Titres de Dofus Retro (EMU129-43)
   var _btnIcon;
   var _ldrIcon;
   var _lblTitle;
   var _mcList;
   var _oItem;
   var addToQueue;
   function TitleItem()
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
         this._lblTitle.text = oItem.label;
         if(oItem.color != undefined)
         {
            this._lblTitle.textColor = oItem.color;
         }
         if(oItem.type != undefined)
         {
            this._ldrIcon.contentPath = dofus.Constants.CLIPS_PATH + "titles/" + oItem.type + ".swf";
            this._ldrIcon._visible = true;
            this._btnIcon._visible = true;
         }
         else
         {
            this._ldrIcon._visible = false;
            this._btnIcon._visible = false;
         }
      }
      else if(this._lblTitle.text != undefined)
      {
         this._oItem = undefined;
         this._lblTitle.text = "";
         this._ldrIcon._visible = false;
         this._btnIcon._visible = false;
      }
   }
   function init()
   {
      super.init(false);
      this._ldrIcon._visible = false;
      this._btnIcon._visible = false;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._btnIcon.addEventListener("over",this);
      this._btnIcon.addEventListener("out",this);
   }
   function over(oEvent)
   {
      if(this._oItem.type != undefined)
      {
         this._mcList.gapi.showTooltip(this._mcList.gapi.api.lang.getText("TITLE_ABOUT_TYPE_" + this._oItem.type),oEvent.target,-20);
      }
   }
   function out(oEvent)
   {
      this._mcList.gapi.hideTooltip();
   }
}
