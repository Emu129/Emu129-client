class dofus.datacenter.NonPlayableCharacter extends ank.battlefield.datacenter.Sprite
{
   var __proto__;
   var _gfxID;
   var _nCustomArtwork;
   var _nExtraClipID;
   var _oNpcText;
   var api;
   var id;
   static var QUICK_ACTIONS = [6,3,1,2,4,5,7,8];
   function NonPlayableCharacter(sID, clipClass, sGfxFile, cellNum, dir, gfxID, customArtwork)
   {
      super();
      this.api = _global.API;
      if(this.__proto__ == dofus.datacenter.NonPlayableCharacter.prototype)
      {
         this.initialize(sID,clipClass,sGfxFile,cellNum,dir,gfxID,customArtwork);
      }
   }
   function set unicID(value)
   {
      this._oNpcText = this.api.lang.getNonPlayableCharactersText(value);
   }
   function get name()
   {
      return this.api.lang.fetchString(this._oNpcText.n);
   }
   // Clic droit ou Maj + clic, comme dans Dofus Retro (EMU129-132) : la première de ces actions que propose le PNJ
   function get quickAction()
   {
      var aActions = this._oNpcText.a;
      var i = 0;
      while(i < QUICK_ACTIONS.length)
      {
         var j = 0;
         while(j < aActions.length)
         {
            if(Number(aActions[j]) == QUICK_ACTIONS[i])
            {
               return this.getActionFunction(QUICK_ACTIONS[i]);
            }
            j = j + 1;
         }
         i = i + 1;
      }
      return undefined;
   }
   function get actions()
   {
      var _loc2_ = new Array();
      var _loc3_ = this._oNpcText.a;
      var _loc4_ = _loc3_.length;
      while(_loc4_-- > 0)
      {
         _loc2_.push({name:this.api.lang.getNonPlayableCharactersActionText(_loc3_[_loc4_]),action:this.getActionFunction(_loc3_[_loc4_])});
      }
      return _loc2_;
   }
   function get gfxID()
   {
      return this._gfxID;
   }
   function set gfxID(value)
   {
      this._gfxID = value;
   }
   function get extraClipID()
   {
      return this._nExtraClipID;
   }
   function set extraClipID(nExtraClipID)
   {
      this._nExtraClipID = nExtraClipID;
   }
   function get customArtwork()
   {
      return this._nCustomArtwork;
   }
   function set customArtwork(nCustomArtwork)
   {
      this._nCustomArtwork = nCustomArtwork;
   }
   function initialize(sID, clipClass, sGfxFile, cellNum, dir, gfxID, customArtwork)
   {
      super.initialize(sID,clipClass,sGfxFile,cellNum,dir);
      this._gfxID = gfxID;
      this._nCustomArtwork = customArtwork;
   }
   function getActionFunction(nActionID)
   {
      switch(nActionID)
      {
         case 1:
            return {object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.startExchange,params:[0,this.id]};
         case 2:
            return {object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.startExchange,params:[2,this.id]};
         case 3:
            return {object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.startDialog,params:[this.id]};
         case 4:
            return {object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.startExchange,params:[9,this.id]};
         case 5:
            return {object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.startExchange,params:[10,this.id]};
         case 6:
            return {object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.startExchange,params:[11,this.id]};
         case 7:
            return {object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.startExchange,params:[17,this.id]};
         case 8:
            return {object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.startExchange,params:[18,this.id]};
         default:
            return new Object();
      }
   }
}
