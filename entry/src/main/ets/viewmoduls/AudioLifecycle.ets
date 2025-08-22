export  interface  AudioLifecycle{
  'idle'?: () => void;
  'initialized'?: () => void;
  'prepared'?: () => void;
  'playing'?: () => void;
  'completed'?: () => void;
  'stopped'?: () => void;
  'released'?: () => void;
  'seekDone'?: () => void;
  'timeUpdate'?:(time:number) => void;
  'durationUpdate'?:(duration:number) => void;
  'reset'?: () => void;

}