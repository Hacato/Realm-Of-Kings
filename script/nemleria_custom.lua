NemleriaCustom=NemleriaCustom or {}
local N=NemleriaCustom
N.SET=0x192
N.DREAM=70155677
N.RESET=RESET_EVENT|RESETS_STANDARD
N.ENDRESET=N.RESET|RESET_PHASE|PHASE_END
function N.card(c) return c:IsSetCard(N.SET) end
function N.mon(c) return N.card(c) and c:IsMonster() end
function N.spell(c) return N.card(c) and c:IsSpell() end
function N.dream(tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,N.DREAM),tp,LOCATION_EXTRA,0,1,nil) end
function N.fd(tp) return Duel.GetMatchingGroupCount(Card.IsFacedown,tp,LOCATION_REMOVED,0,nil) end
function N.effect(c,typ,code,range,desc,limit,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ)
 if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if limit then if limit==true then e:SetCountLimit(1) else e:SetCountLimit(1,limit) end end
 if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if con then e:SetCondition(con) end;if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end
 c:RegisterEffect(e);return e
end
function N.single(c,code,val,reset) local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(code);e:SetValue(val);if reset then e:SetReset(reset) end;c:RegisterEffect(e);return e end
function N.extra_f(c) return c:IsFacedown() and not c:IsCode(N.DREAM) and c:IsAbleToRemoveAsCost(POS_FACEDOWN) end
function N.banishcost(n,lock)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(N.extra_f,tp,LOCATION_EXTRA,0,n,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);Duel.Remove(Duel.SelectMatchingCard(tp,N.extra_f,tp,LOCATION_EXTRA,0,n,n,nil),POS_FACEDOWN,REASON_COST)
  if lock then
   local es=Effect.CreateEffect(e:GetHandler());es:SetType(EFFECT_TYPE_FIELD);es:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON);es:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH);es:SetTargetRange(1,0)
   es:SetTarget(lock);es:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(es,tp)
  end
 end
end
function N.lock(e,tp,f)
 local es=Effect.CreateEffect(e:GetHandler());es:SetType(EFFECT_TYPE_FIELD);es:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON);es:SetProperty(EFFECT_FLAG_PLAYER_TARGET);es:SetTargetRange(1,0);es:SetTarget(f);es:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(es,tp)
end
function N.never(e,tc) return not N.mon(tc) end
function N.pendlock(e,tc) return tc:IsLocation(LOCATION_EXTRA) and not tc:IsType(TYPE_PENDULUM) end
function N.search(f,loc,except)
 local function sf(tc) return f(tc) and tc:IsAbleToHand() and (not tc:IsLocation(LOCATION_EXTRA|LOCATION_REMOVED) or tc:IsFaceup()) end
 return function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(sf),tp,loc,0,1,except) end;Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,loc) end,
 function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(sf),tp,loc,0,1,1,except);if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
 end
end
function N.dreamdex(tp,loc)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT);local g=Duel.SelectMatchingCard(tp,Card.IsCode,tp,loc,0,1,1,nil,N.DREAM)
 if #g>0 then return Duel.SendtoExtraP(g,tp,REASON_EFFECT)>0 end
 return false
end
function N.spself(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler();if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
end
function N.spselfop(e,tp) local c=e:GetHandler();if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
function N.summonf(tc,e,tp) return N.mon(tc) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function N.creator(c,id,mode)
 N.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_HAND,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return N.spself(e,tp,eg,ep,ev,re,r,rp,0) and Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_DECK,0,1,nil,N.DREAM) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
 end,function(e,tp)
  local a=N.dreamdex(tp,LOCATION_DECK)
  local b=c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0
  if not (a and b) then return end
  local function f(tc) return mode=="destroy" or (not tc:IsOriginalType(TYPE_EXTRA|TYPE_TOKEN) and tc:IsAbleToHand()) end
  if Duel.IsExistingMatchingCard(f,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
   Duel.Hint(HINT_SELECTMSG,tp,mode=="destroy" and HINTMSG_DESTROY or HINTMSG_RTOHAND);local g=Duel.SelectMatchingCard(tp,f,tp,0,LOCATION_ONFIELD,1,1,nil)
   local ct=mode=="destroy" and Duel.Destroy(g,REASON_EFFECT) or Duel.SendtoHand(g,nil,REASON_EFFECT)
   if ct>0 then Duel.Draw(1-tp,1,REASON_EFFECT) end
  end
 end,nil,Cost.Discard(nil,true),CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
end
function N.pop(e,tp,mode)
 local f=mode=="ban" and Card.IsAbleToRemove or aux.TRUE
 Duel.Hint(HINT_SELECTMSG,tp,mode=="ban" and HINTMSG_REMOVE or HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,f,tp,0,LOCATION_ONFIELD,1,1,nil)
 if #g>0 then if mode=="ban" then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) else Duel.Destroy(g,REASON_EFFECT) end end
end
function N.protect_bedroom(c)
 aux.GlobalCheck(N,function()
  local es=Effect.GlobalEffect();es:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);es:SetCode(EVENT_REMOVE)
  es:SetOperation(function(e,tp,eg)
   for p=0,1 do
    local ct=eg:FilterCount(function(tc) return tc:IsPreviousLocation(LOCATION_EXTRA) and tc:IsPreviousControler(p) end,nil)
    for i=1,ct do Duel.RegisterFlagEffect(p,2004000005,RESET_PHASE|PHASE_END,0,1) end
   end
  end);Duel.RegisterEffect(es,0)
 end)
 local es=Effect.CreateEffect(c);es:SetType(EFFECT_TYPE_FIELD);es:SetCode(EFFECT_CANNOT_DISABLE);es:SetRange(LOCATION_FZONE);es:SetTargetRange(LOCATION_ONFIELD,LOCATION_ONFIELD);es:SetTarget(function(e,tc) return Duel.GetFlagEffect(tc:GetControler(),2004000005)>=5 end);c:RegisterEffect(es)
 local e2=Effect.CreateEffect(c);e2:SetType(EFFECT_TYPE_FIELD);e2:SetCode(EFFECT_CANNOT_DISEFFECT);e2:SetRange(LOCATION_FZONE);e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET);e2:SetTargetRange(1,1);e2:SetValue(function(e,ch)
  local te,loc,p=Duel.GetChainInfo(ch,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_PLAYER)
  return te and (loc&LOCATION_ONFIELD)>0 and Duel.GetFlagEffect(p,2004000005)>=5
 end);c:RegisterEffect(e2)
end
