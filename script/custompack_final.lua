CustomPackFinal=CustomPackFinal or {}
local F=CustomPackFinal
F.AZ=0xf16;F.MAG=0x98
F.RESET=RESET_EVENT|RESETS_STANDARD
function F.effect(c,typ,code,range,desc,limit,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ);if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if limit then if limit==true then e:SetCountLimit(1) else e:SetCountLimit(1,limit) end end
 if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if con then e:SetCondition(con) end;if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end;c:RegisterEffect(e);return e
end
function F.dark(tc) return tc:IsAttribute(ATTRIBUTE_DARK) and tc:IsRace(RACE_SPELLCASTER) end
function F.level47(tc) return tc:IsLevel(4,7) end
function F.pfree(tp) return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
function F.search(f)
 return function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil,tp) end;Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK) end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil,tp);if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
 end
end
function F.anne(c)
 local id=2003000030
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS);e:SetCode(EVENT_SPSUMMON_SUCCESS);e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE);e:SetOperation(function(e,tp,eg,ep,ev,re)
  local tc=e:GetHandler()
  local chains=re and re:GetHandler():IsCode(2003000041)
  local ef=Effect.CreateEffect(tc);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_CANNOT_BE_MATERIAL);ef:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE);ef:SetValue(function(_,sc) return not (chains and sc and sc:IsRace(RACE_SPELLCASTER)) end);ef:SetReset(F.RESET|RESET_PHASE|PHASE_END);tc:RegisterEffect(ef)
 end);c:RegisterEffect(e)
 local tg,op=F.search(function(tc) return tc:IsSetCard(F.AZ) and tc:IsSpellTrap() and tc:IsAbleToHand() end)
 local e2=F.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SUMMON_SUCCESS,nil,0,nil,tg,op,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 local e3=e2:Clone();e3:SetCode(EVENT_FLIP);c:RegisterEffect(e3)
 F.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_SPSUMMON_SUCCESS,nil,1,id,nil,function(e,tp)
  local tc=e:GetHandler()
  local ef=Effect.CreateEffect(tc);ef:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);ef:SetCode(EVENT_CHAIN_ACTIVATING);ef:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and re:IsMonsterEffect() and re:GetHandler():IsSetCard(F.AZ) end);ef:SetOperation(function(e,tp,eg,ep,ev,re) Duel.NegateEffect(ev);e:Reset() end);ef:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(ef,tp)
  aux.DelayedOperation(tc,PHASE_END,id+100,e,tp,function(g) Duel.SendtoGrave(g,REASON_EFFECT) end,nil,0,1,3400)
 end,nil,nil,nil,EFFECT_FLAG_DELAY)
end
function F.lumina(c)
 local id=2003000080
 c:EnableReviveLimit();Synchro.AddProcedure(c,function(tc) return tc:IsRace(RACE_SPELLCASTER) and tc:IsAttribute(ATTRIBUTE_LIGHT) end,1,1,Synchro.NonTuner(function(tc) return tc:IsAttribute(ATTRIBUTE_LIGHT) end),1,99)
 local f=function(tc,e,tp) return tc:IsAttribute(ATTRIBUTE_LIGHT) and tc:HasLevel() and tc:IsLevelBelow(4) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 F.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and f(chkc,e,tp) end
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,nil,e,tp) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,1,nil,e,tp);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
   Duel.BreakEffect();local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_ADD_TYPE);ef:SetValue(TYPE_TUNER);ef:SetReset(F.RESET|RESET_PHASE|PHASE_END);tc:RegisterEffect(ef)
  end
 end,nil,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 local lf=function(tc) return tc:IsFaceup() and tc:HasLevel() end
 F.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,2,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsLocation(LOCATION_MZONE) and lf(chkc) end
  if chk==0 then return Duel.IsExistingTarget(lf,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP);Duel.SelectTarget(tp,lf,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget();if not tc or not tc:IsFaceup() or not tc:IsRelateToEffect(e) or not tc:HasLevel() then return end
  local sign=1;if tc:IsLevelAbove(2) and Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))==1 then sign=-1 end
  local max=sign==1 and 4 or math.min(4,tc:GetLevel()-1);local a={};for i=1,max do a[i]=i end;local v=Duel.AnnounceNumber(tp,table.unpack(a))*sign
  local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_UPDATE_LEVEL);ef:SetValue(v);ef:SetReset(F.RESET);tc:RegisterEffect(ef)
 end,nil,nil,CATEGORY_LVCHANGE,EFFECT_FLAG_CARD_TARGET)
end
