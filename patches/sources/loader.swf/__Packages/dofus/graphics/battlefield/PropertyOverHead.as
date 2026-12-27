class dofus.graphics.battlefield.PropertyOverHead extends dofus.graphics.battlefield.AbstractTextOverHead
{
   // Maison survolée, comme dans Dofus Retro (EMU129-137) : son nom, son propriétaire, sa guilde et son prix
   var _txtName;
   var _txtOwner;
   var attachMovie;
   var createTextField;
   static var ICON_SIZE = 30;
   static var GUILD_COLOR = "#c09fe1";
   function PropertyOverHead(oHouse)
   {
      super();
      this.initialize();
      this.draw(oHouse);
   }
   function initialize()
   {
      super.initialize();
      this.createTextField("_txtName",30,0,-2 + dofus.graphics.battlefield.AbstractTextOverHead.HEIGHT_SPACER,0,0);
      this.createTextField("_txtOwner",40,0,13 + dofus.graphics.battlefield.AbstractTextOverHead.HEIGHT_SPACER,0,0);
   }
   function draw(oHouse)
   {
      this.setText(this._txtName,oHouse.name);
      this.setText(this._txtOwner,this.getOwner(oHouse));
      var _loc3_ = dofus.graphics.battlefield.AbstractTextOverHead.WIDTH_SPACER;
      var _loc4_ = dofus.graphics.battlefield.AbstractTextOverHead.HEIGHT_SPACER;
      var _loc5_ = Math.ceil(Math.max(this._txtName.textWidth,this._txtOwner.textWidth)) + ICON_SIZE + _loc3_ * 4;
      this.drawBackground(_loc5_,ICON_SIZE + _loc4_ * 2,dofus.graphics.battlefield.AbstractTextOverHead.BACKGROUND_COLOR);
      this._txtName._x = this._txtOwner._x = (- _loc5_) / 2 + ICON_SIZE + _loc3_ * 2;
      var _loc6_ = Math.ceil((- _loc5_) / 2) + _loc3_;
      if(oHouse.guildName != undefined)
      {
         this.attachMovie("Emblem","_eEmblem",100,{_x:_loc6_,_y:_loc4_,_width:ICON_SIZE,_height:ICON_SIZE,data:oHouse.guildEmblem,shadow:true});
      }
      else
      {
         this.attachMovie("Loader","_ldrIcon",100,{_x:_loc6_,_y:_loc4_,_width:ICON_SIZE,_height:ICON_SIZE,contentPath:"HouseIcon",scaleContent:true});
      }
   }
   function setText(txtField, sText)
   {
      txtField.setNewTextFormat(dofus.graphics.battlefield.AbstractTextOverHead.TEXT_SMALL_FORMAT);
      txtField.embedFonts = true;
      txtField.autoSize = "left";
      txtField.selectable = false;
      txtField.html = true;
      txtField.htmlText = sText;
   }
   function getOwner(oHouse)
   {
      var _loc3_ = _global.API.lang;
      var _loc4_;
      if(oHouse.localOwner)
      {
         _loc4_ = _loc3_.getText("MY_HOME");
      }
      else if(oHouse.ownerName == undefined)
      {
         _loc4_ = _loc3_.getText("NO_OWNER");
      }
      else if(oHouse.ownerName == "?")
      {
         _loc4_ = _loc3_.getText("HOUSE_WITH_NO_OWNER");
      }
      else
      {
         _loc4_ = _loc3_.getText("HOME") + " " + oHouse.ownerName;
      }
      if(oHouse.guildName != undefined)
      {
         _loc4_ += "<font color=\"" + GUILD_COLOR + "\"> - " + oHouse.guildName + "</font>";
      }
      if(oHouse.isForSale && !_global.isNaN(oHouse.price))
      {
         _loc4_ += " (" + _loc3_.getText("FOR_SALE_AT",[new ank.utils.ExtendedString(oHouse.price).addMiddleChar(_loc3_.getConfigText("THOUSAND_SEPARATOR"),3) + "k"]) + ")";
      }
      return _loc4_;
   }
}
