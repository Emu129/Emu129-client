// Démarrage du pack Remastered à 60 images/s (EMU129-55) : ce film fixe la cadence et charge loader.swf.
// Les réglages enregistrés restent ceux de loader.swf, car c'est son code qui les lit.
_global.EMU_FRAMERATE_60 = true;
var mcDofus = this.createEmptyMovieClip("dofusMc",1);
mcDofus.loadMovie("loader.swf");
