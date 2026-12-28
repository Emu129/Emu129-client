// Fait avancer les déplacements des personnages (EMU129-257). Le 1.29 les replaçait toutes les 40 ms, soit 25 fois par
// seconde au plus ; comme dans Dofus Retro, ils avancent maintenant à chaque image.
class ank.utils.CyclicTimer extends Object
{
   static var _aFunctions = new Array();
   static var _oCyclicTimer = new ank.utils.CyclicTimer();
   static var _mcTicker;
   function CyclicTimer()
   {
      super();
   }
   static function getInstance()
   {
      return _oCyclicTimer;
   }
   static function addFunction(oRef, oObjFn, fFunction, aParams, oObjFnEnd, fFunctionEnd, aParamsEnd)
   {
      _aFunctions.push({objRef:oRef,objFn:oObjFn,fn:fFunction,params:aParams,objFnEnd:oObjFnEnd,fnEnd:fFunctionEnd,paramsEnd:aParamsEnd});
      startTicking();
   }
   static function removeFunction(oRef)
   {
      var i = _aFunctions.length - 1;
      while(i >= 0)
      {
         if(oRef == _aFunctions[i].objRef)
         {
            _aFunctions.splice(i,1);
         }
         i = i - 1;
      }
   }
   static function clear()
   {
      stopTicking();
      _aFunctions = new Array();
   }
   static function startTicking()
   {
      if(_mcTicker._name == undefined)
      {
         _mcTicker = _root.createEmptyMovieClip("_mcCyclicTimer",_root.getNextHighestDepth());
      }
      if(_mcTicker.onEnterFrame == undefined)
      {
         _mcTicker.onEnterFrame = function()
         {
            ank.utils.CyclicTimer.doCycle();
         };
      }
   }
   static function stopTicking()
   {
      delete _mcTicker.onEnterFrame;
   }
   static function doCycle()
   {
      var i = _aFunctions.length - 1;
      var oFunction;
      while(i >= 0)
      {
         oFunction = _aFunctions[i];
         if(!oFunction.fn.apply(oFunction.objFn,oFunction.params))
         {
            onFunctionEnd(i,oFunction);
         }
         i = i - 1;
      }
      if(_aFunctions.length == 0)
      {
         stopTicking();
      }
   }
   static function onFunctionEnd(nIndex, oFunction)
   {
      oFunction.fnEnd.apply(oFunction.objFnEnd,oFunction.paramsEnd);
      _aFunctions.splice(nIndex,1);
   }
}
