class dofus.datacenter.HuntMatchmakingStatus
{
   // Où en est la recherche de traque du joueur (Dofus Retro, EMU129-146)
   var _bActive;
   var _sStatus;
   static var WAITING_FOR_TARGET = "WAITING_FOR_TARGET";
   static var TARGET_FOUND = "WAITING_FOR_START_CONFIRMATION";
   static var TIMEOUT = "WAITING_FOR_START_CONFIRMATION_TIMEOUT";
   static var LEFT = "PLAYER_LEFT_MATCHMAKING";
   static var STARTED = "HUNT_STARTED";
   function HuntMatchmakingStatus(sStatus)
   {
      this._sStatus = sStatus;
      this._bActive = sStatus == WAITING_FOR_TARGET || sStatus == TARGET_FOUND;
   }
   function get isActive()
   {
      return this._bActive;
   }
   function get isTargetFound()
   {
      return this._sStatus == TARGET_FOUND;
   }
   function get status()
   {
      return this._sStatus;
   }
}
