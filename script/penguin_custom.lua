PenguinCustom=PenguinCustom or {}
local P=PenguinCustom
P.SET=0x5a
P.RESET=RESET_EVENT|RESETS_STANDARD
function P.mon(c) return c:IsSetCard(P.SET) and c:IsMonster() end
function P.effect(c,typ,code,range,desc,limit,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ)
 if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if limit then if limit==true then e:SetCountLimit(1) else e:SetCountLimit(1,limit) end end
 if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if con then e:SetCondition(con) end;if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end
 c:RegisterEffect(e);return e
end
function P.target(f,loc1,loc2,min,max,cat,action,hint)
 return function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsLocation(chkc:IsControler(tp) and loc1 or loc2) and f(chkc) end
  if chk==0 then return Duel.IsExistingTarget(f,tp,loc1,loc2,min,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,hint);local g=Duel.SelectTarget(tp,f,tp,loc1,loc2,min,max,nil)
  Duel.SetOperationInfo(0,cat,g,#g,0,0)
 end,function(e,tp)
  local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
  if #g>0 then action(g) end
 end
end
function P.bounce(g) Duel.SendtoHand(g,nil,REASON_EFFECT) end
function P.shuffle(g) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
function P.flip(g) Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE) end
function P.flipfilter(c) return c:IsFaceup() and c:IsCanTurnSet() end
function P.search(f,loc)
 return function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(f),tp,loc,0,1,nil) end;Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,loc) end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(f),tp,loc,0,1,1,nil);if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
 end
end
function P.spfilter(c,e,tp,pos,low)
 return P.mon(c) and (not low or c:IsLevelBelow(4)) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,pos)
end
function P.revive(loc,pos,n,low)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>=n and Duel.IsPlayerCanSpecialSummonCount(tp,n) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(P.spfilter),tp,loc,0,n,nil,e,tp,pos,low) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,n,tp,loc)
 end,function(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<n or not Duel.IsPlayerCanSpecialSummonCount(tp,n) then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(P.spfilter),tp,loc,0,n,n,nil,e,tp,pos,low)
  if #g==n then Duel.SpecialSummon(g,0,tp,tp,false,false,pos);if pos==POS_FACEDOWN_DEFENSE then Duel.ConfirmCards(1-tp,g) end end
 end
end
function P.pengchain(e,tp,eg,ep,ev,re) return re and re:IsMonsterEffect() and re:GetHandler():IsSetCard(P.SET) end
function P.pengsent(e,tp,eg,ep,ev,re) return re and re:GetHandler():IsSetCard(P.SET) and e:GetHandler():IsReason(REASON_EFFECT|REASON_COST) end
function P.cont(c,id,trap)
 P.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil)
 local f=function(tc) return (trap and tc:IsMonster() or not trap and tc:IsSpellTrap()) and tc:IsAbleToDeck() end
 local tg,op=P.target(f,0,LOCATION_ONFIELD,1,1,CATEGORY_TODECK,P.shuffle,HINTMSG_TODECK)
 P.effect(c,EFFECT_TYPE_QUICK_O,EVENT_CHAINING,LOCATION_SZONE,0,true,tg,op,P.pengchain,nil,CATEGORY_TODECK,EFFECT_FLAG_CARD_TARGET)
 local a,b=P.revive(LOCATION_GRAVE,trap and POS_FACEDOWN_DEFENSE or POS_FACEUP,trap and 1 or 2,not trap)
 P.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,1,id,a,b,P.pengsent,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
end
