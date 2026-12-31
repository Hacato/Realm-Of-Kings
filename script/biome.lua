BiomeCustom=BiomeCustom or {}
local B=BiomeCustom
B.SET=0x413;B.SYL=0x90
B.RESET=RESET_EVENT|RESETS_STANDARD
function B.mon(c) return c:IsSetCard(B.SET) and c:IsMonster() end
function B.rit(c) return B.mon(c) and c:IsRitualMonster() end
function B.syl(c) return c:IsSetCard(B.SYL) or c:IsSetCard(B.SET) end
function B.effect(c,typ,code,range,desc,limit,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ);if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if limit then if limit==true then e:SetCountLimit(1) else e:SetCountLimit(1,limit) end end
 if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if con then e:SetCondition(con) end;if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end;c:RegisterEffect(e);return e
end
function B.reveal(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler();if chk==0 then return not c:IsPublic() end
 Duel.ConfirmCards(1-tp,c);local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_PUBLIC);ef:SetProperty(EFFECT_FLAG_CANNOT_DISABLE);ef:SetReset(B.RESET|RESET_PHASE|PHASE_END|RESET_OPPO_TURN);c:RegisterEffect(ef)
end
function B.disc(tc) return tc:IsDiscardable(REASON_EFFECT|REASON_DISCARD) end
function B.discard(tp)
 return Duel.DiscardHand(tp,B.disc,1,1,REASON_EFFECT|REASON_DISCARD)>0
end
function B.plantsent(e,tp,eg,ep,ev,re)
 local c=e:GetHandler();local rc=c:GetReasonCard()
 return (re and re:IsMonsterEffect() and re:GetHandler():IsRace(RACE_PLANT)) or (rc and rc:IsRace(RACE_PLANT))
end
function B.notown(e,tp,eg,ep,ev,re) return B.plantsent(e,tp,eg,ep,ev,re) and (not re or re:GetHandler()~=e:GetHandler()) end
function B.spf(tc,e,tp,lo,hi,pos) return tc:IsRace(RACE_PLANT) and tc:IsLevelAbove(lo) and tc:IsLevelBelow(hi) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false,pos) end
function B.sp(e,tp,lo,hi,pos)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,B.spf,tp,LOCATION_DECK,0,1,1,nil,e,tp,lo,hi,pos);if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,pos) end
end
function B.sptg(lo,hi,pos,discard)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(B.spf,tp,LOCATION_DECK,0,1,nil,e,tp,lo,hi,pos) and (not discard or Duel.IsExistingMatchingCard(B.disc,tp,LOCATION_HAND,0,1,nil)) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 end
end
function B.search(f,loc,n)
 n=n or 1
 local function sf(tc) return f(tc) and tc:IsAbleToHand() end
 return function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(sf),tp,loc,0,n,nil) end;Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,n,tp,loc) end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(sf),tp,loc,0,n,n,nil);if #g==n then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g);return true end
 end
end
function B.reveal_search(c,id,code)
 local tg,op=B.search(function(tc) return tc:IsCode(code) end,LOCATION_DECK)
 B.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(B.disc,tp,LOCATION_HAND,0,1,nil) and tg(e,tp,eg,ep,ev,re,r,rp,0) end;tg(e,tp,eg,ep,ev,re,r,rp,1) end,function(e,tp) if B.discard(tp) then op(e,tp) end end,nil,B.reveal,CATEGORY_TOHAND)
end
function B.ritbase(c) c:EnableReviveLimit() end
function B.pend(c)
 Pendulum.AddProcedure(c)
 B.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F,EVENT_SPSUMMON_SUCCESS,LOCATION_PZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return c:IsAbleToHand() end end,function(e,tp) if c:IsRelateToEffect(e) then Duel.SendtoHand(c,nil,REASON_EFFECT) end end,function(e,tp,eg) return eg:IsExists(function(tc) return tc:IsControler(tp) and tc:IsSummonType(SUMMON_TYPE_RITUAL) end,1,nil) end,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
end
function B.negate(c,id,idx,con,cost,after,ban)
 B.effect(c,EFFECT_TYPE_QUICK_O,EVENT_CHAINING,LOCATION_MZONE,idx,{id,idx},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsChainNegatable(ev) and (not after or Duel.IsExistingMatchingCard(function(tc) return tc:IsFaceup() and B.mon(tc) and tc:IsReleasableByEffect() end,tp,LOCATION_MZONE,0,1,nil)) end
  Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 end,function(e,tp,eg,ep,ev,re)
  if Duel.NegateActivation(ev) then
   local tc=re:GetHandler()
   local gone=0;if tc:IsRelateToEffect(re) then if ban then gone=Duel.Remove(tc,POS_FACEUP,REASON_EFFECT) else gone=Duel.Destroy(tc,REASON_EFFECT) end end
   if after and gone>0 then local f=function(x) return x:IsFaceup() and B.mon(x) and x:IsReleasableByEffect() end;local g=Duel.GetMatchingGroup(f,tp,LOCATION_MZONE,0,nil);if #g>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE);Duel.Release(g:Select(tp,1,1,nil),REASON_EFFECT) end end
  end
 end,con,cost,CATEGORY_NEGATE|(ban and CATEGORY_REMOVE or CATEGORY_DESTROY))
end
function B.pop(c,id,idx,ban)
 local f=ban and Card.IsAbleToRemove or aux.TRUE
 B.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,idx,{id,idx},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,ban and LOCATION_ONFIELD or 0,LOCATION_ONFIELD,1,nil) end
 end,function(e,tp) Duel.Hint(HINT_SELECTMSG,tp,ban and HINTMSG_REMOVE or HINTMSG_DESTROY);local g=Duel.SelectMatchingCard(tp,f,tp,ban and LOCATION_ONFIELD or 0,LOCATION_ONFIELD,1,1,nil);if #g>0 then if ban then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) else Duel.Destroy(g,REASON_EFFECT) end end end,B.plantsent,nil,ban and CATEGORY_REMOVE or CATEGORY_DESTROY,EFFECT_FLAG_DELAY)
end
function B.shufflehand(tp,n)
 if Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)<n then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,n,n,nil);if #g==n then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
end
