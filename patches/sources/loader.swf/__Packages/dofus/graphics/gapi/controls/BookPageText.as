class dofus.graphics.gapi.controls.BookPageText extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _oPage;
   var _txtPage;
   var addToQueue;
   var initialized;
   var owner;
   static var CLASS_NAME = "BookPageText";
   function BookPageText()
   {
      super();
   }
   function set page(oPage)
   {
      this._oPage = oPage;
      if(this.initialized)
      {
         this.updateData();
      }
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this._txtPage.wordWrap = true;
      this._txtPage.multiline = true;
      this._txtPage.embedFonts = true;
      this.addToQueue({object:this,method:this.updateData});
   }
   function updateData()
   {
      this.setCssStyle(this._oPage.cssFile);
   }
   function setCssStyle(sCssFile)
   {
      var _loc3_ = new TextField.StyleSheet();
      _loc3_.owner = this;
      _loc3_.onLoad = function()
      {
         this.owner.layoutContent(this);
      };
      _loc3_.load(sCssFile);
   }
   function layoutContent(ssStyle)
   {
      // Dans les limites du papier, avec l'image à côté du texte (EMU129-158)
      dofus.utils.DocumentLayout.show(this,this._txtPage,this._oPage.text,ssStyle,272,285);
   }
}
