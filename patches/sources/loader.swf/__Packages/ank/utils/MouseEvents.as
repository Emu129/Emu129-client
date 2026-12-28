class ank.utils.MouseEvents
{
   function MouseEvents()
   {
   }
   static function addListener(oListener)
   {
      Mouse.addListener(oListener);
      garbageCollector();
   }
   // Retire les clips qui n'existent plus. Un écouteur qui n'est pas un clip (boutons et jauge de la barre du bas,
   // GameManager) n'a pas de _target non plus, mais il sert encore (EMU129-270).
   static function garbageCollector()
   {
      var _loc2_ = Mouse._listeners;
      var _loc3_ = _loc2_.length - 1;
      var _loc4_;
      while(_loc3_ >= 0)
      {
         _loc4_ = _loc2_[_loc3_];
         if(_loc4_ == undefined || typeof _loc4_ == "movieclip" && _loc4_._target == undefined)
         {
            _loc2_.splice(_loc3_,1);
         }
         _loc3_ = _loc3_ - 1;
      }
   }
}
