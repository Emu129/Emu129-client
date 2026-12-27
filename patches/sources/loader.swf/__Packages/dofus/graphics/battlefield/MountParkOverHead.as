class dofus.graphics.battlefield.MountParkOverHead extends dofus.graphics.battlefield.AbstractTextOverHead
{
   // Enclos survolé, comme dans Dofus Retro (EMU129-145) : son nom, sa taille, sa guilde et son prix
   var _txtInfo;
   var _txtName;
   var _txtOwner;
   var attachMovie;
   var createTextField;
   static var ICON_SIZE = 30;
   function MountParkOverHead(oMountPark)
   {
      super();
      this.initialize();
      this.draw(oMountPark);
   }
   function initialize()
   {
      super.initialize();
      var _loc3_ = dofus.graphics.battlefield.AbstractTextOverHead.HEIGHT_SPACER;
      this.createTextField("_txtName",30,0,-2 + _loc3_,0,0);
      this.createTextField("_txtInfo",40,0,9 + _loc3_,0,0);
      this.createTextField("_txtOwner",50,0,25 + _loc3_,0,0);
   }
   function draw(oMountPark)
   {
      var _loc3_ = _global.API.lang;
      var _loc4_ = dofus.graphics.battlefield.AbstractTextOverHead.WIDTH_SPACER;
      var _loc5_ = dofus.graphics.battlefield.AbstractTextOverHead.HEIGHT_SPACER;
      this.setText(this._txtName,"<b>" + _loc3_.getText(!oMountPark.isPublic ? "MOUNTPARK_GUILD" : "MOUNTPARK_PUBLIC") + "</b>");
      this.setText(this._txtInfo,_loc3_.getText("MOUNTPARK_INFOS",[oMountPark.size,oMountPark.items]));
      var _loc6_ = ICON_SIZE;
      if(oMountPark.isPublic)
      {
         this._txtInfo._y = 13 + _loc5_;
         this._txtOwner._visible = false;
      }
      else
      {
         this.setText(this._txtOwner,this.getOwner(oMountPark));
         _loc6_ += Math.ceil(this._txtOwner.textHeight);
      }
      var _loc7_ = Math.ceil(Math.max(Math.max(this._txtName.textWidth,this._txtInfo.textWidth),this._txtOwner.textWidth)) + ICON_SIZE + _loc4_ * 4;
      var _loc8_ = _loc6_ + _loc5_ * 2;
      this.drawBackground(_loc7_,_loc8_,dofus.graphics.battlefield.AbstractTextOverHead.BACKGROUND_COLOR);
      this._txtName._x = this._txtInfo._x = this._txtOwner._x = (- _loc7_) / 2 + ICON_SIZE + _loc4_ * 2;
      var _loc9_ = Math.ceil((- _loc7_) / 2) + _loc4_;
      var _loc10_ = Math.ceil((_loc8_ - ICON_SIZE) / 2);
      if(!oMountPark.isPublic && (oMountPark.guildName != undefined && oMountPark.guildName != ""))
      {
         this.attachMovie("Emblem","_eEmblem",100,{_x:_loc9_,_y:_loc10_,_width:ICON_SIZE,_height:ICON_SIZE,data:oMountPark.guildEmblem,shadow:true});
      }
      else
      {
         this.attachMovie("Loader","_ldrIcon",100,{_x:_loc9_,_y:_loc10_,_width:ICON_SIZE,_height:ICON_SIZE,contentPath:"FarmIcon",scaleContent:true});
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
   function getOwner(oMountPark)
   {
      var _loc3_ = _global.API.lang;
      var _loc4_;
      if(oMountPark.hasNoOwner || (oMountPark.guildName == undefined || oMountPark.guildName == ""))
      {
         _loc4_ = _loc3_.getText("NO_OWNER");
      }
      else
      {
         _loc4_ = "<b>" + oMountPark.guildName + "</b>";
      }
      if(oMountPark.price > 0)
      {
         _loc4_ += " (" + _loc3_.getText("FOR_SALE_AT",[new ank.utils.ExtendedString(oMountPark.price).addMiddleChar(_loc3_.getConfigText("THOUSAND_SEPARATOR"),3) + "k"]) + ")";
      }
      return _loc4_;
   }
}
