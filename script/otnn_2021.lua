OTNN2021=OTNN2021 or {}
local T=OTNN2021
T.SET=0x993
T.RESET=RESET_EVENT|RESETS_STANDARD
function T.xyz(c) return c:IsFaceup() and c:IsSetCard(T.SET) and c:IsXyzMonster() end
function T.no_xyz(tp) return not Duel.IsExistingMatchingCard(T.xyz,tp,LOCATION_MZONE,0,1,nil) end
function T.family(c) return c:IsSetCard(T.SET) end
function T.effect(c,typ,code,range,desc,limit,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ);if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if limit then if limit==true then e:SetCountLimit(1) else e:SetCountLimit(1,limit) end end
 if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if con then e:SetCondition(con) end;if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end;c:RegisterEffect(e);return e
end
function T.warrior(c) return c:IsRace(RACE_WARRIOR) and not c:IsType(TYPE_XYZ) end
function T.pilot(c,id,tail,bonus)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_SPSUMMON_PROC);e:SetProperty(EFFECT_FLAG_UNCOPYABLE);e:SetRange(LOCATION_HAND);e:SetCountLimit(1,id);e:SetCondition(function(e,tc)
  if tc==nil then return true end;local tp=tc:GetControler();return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and T.no_xyz(tp)
 end);c:RegisterEffect(e)
 local function sf(tc,lv) return tc:IsRace(RACE_WARRIOR) and tc:IsLevel(lv) and tc:IsAbleToHand() end
 T.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(sf,tp,LOCATION_DECK,0,1,nil,c:GetLevel()) end
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 end,function(e,tp)
  if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,sf,tp,LOCATION_DECK,0,1,1,nil,c:GetLevel());if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
 end,function() return c:IsSummonType(SUMMON_TYPE_NORMAL) and c:GetTurnID()==Duel.GetTurnCount() end,nil,CATEGORY_TOHAND|CATEGORY_SEARCH)
 local function bf(tc) return T.warrior(tc) and tc:IsAbleToRemove() end
 local function xf(tc,e,tp) return tc:IsCode(tail) and Duel.GetLocationCountFromEx(tp,tp,nil,tc)>0 and tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) end
 T.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_GRAVE,2,{id,2},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(bf),tp,LOCATION_GRAVE,0,1,c) and Duel.IsExistingMatchingCard(xf,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
  Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
 end,function(e,tp)
  if not c:IsRelateToEffect(e) or not Duel.IsExistingMatchingCard(xf,tp,LOCATION_EXTRA,0,1,nil,e,tp) then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(bf),tp,LOCATION_GRAVE,0,1,1,c);if #g==0 or Duel.Remove(g,POS_FACEUP,REASON_EFFECT)==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local sc=Duel.SelectMatchingCard(tp,xf,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
  if sc and Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then
   sc:CompleteProcedure();if c:IsRelateToEffect(e) then Duel.Overlay(sc,c,true) end
  end
 end,function(e,tp) return T.no_xyz(tp) end,nil,CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON)
 local em=Effect.CreateEffect(c);em:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS);em:SetCode(EVENT_BE_MATERIAL);em:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
  local rc=c:GetReasonCard();return (r&REASON_XYZ)~=0 and c:IsPreviousLocation(LOCATION_MZONE) and rc and rc:IsSetCard(T.SET) and rc:IsXyzMonster()
 end);em:SetOperation(function(e,tp)
  local rc=c:GetReasonCard();local ef=Effect.CreateEffect(rc);ef:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F);ef:SetCode(EVENT_SPSUMMON_SUCCESS);ef:SetDescription(aux.Stringid(id,3));ef:SetReset(T.RESET);ef:SetCondition(function(e) return e:GetHandler():IsXyzSummoned() end)
  if bonus==1 then
   ef:SetCategory(CATEGORY_ATKCHANGE);ef:SetOperation(function(e,tp) local x=e:GetHandler();local z=Effect.CreateEffect(x);z:SetType(EFFECT_TYPE_SINGLE);z:SetCode(EFFECT_UPDATE_ATTACK);z:SetValue(500);z:SetReset(T.RESET);x:RegisterEffect(z) end)
  elseif bonus==2 then
   ef:SetCategory(CATEGORY_DRAW);ef:SetOperation(function(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end)
  else
   ef:SetCategory(CATEGORY_DAMAGE);ef:SetOperation(function(e,tp) Duel.Damage(1-tp,500,REASON_EFFECT) end)
  end
  rc:RegisterEffect(ef,true)
 end);c:RegisterEffect(em)
end
