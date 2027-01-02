--Fancy HERO Flora Escaflowne
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000383,800000384,800000385,800000379)
 Fusion.AddContactProc(c,s.contactfil,s.contactop,s.splimit)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE)
 e:SetCode(EFFECT_ADD_ATTRIBUTE)
 e:SetValue(ATTRIBUTE_WATER|ATTRIBUTE_EARTH|ATTRIBUTE_FIRE|ATTRIBUTE_WIND)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e2:SetValue(function(e,tc) return tc and tc:IsAttribute(ATTRIBUTE_DARK) end)
 c:RegisterEffect(e2)
 local e3=e:Clone()
 e3:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
 e3:SetCondition(function(e) local tc=e:GetHandler():GetBattleTarget() return tc and tc:IsAttribute(ATTRIBUTE_DARK) end)
 e3:SetValue(1)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_DRAW)
 e4:SetType(EFFECT_TYPE_IGNITION)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCountLimit(1)
 e4:SetTarget(s.tg)
 e4:SetOperation(s.op)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,1))
 e5:SetCategory(CATEGORY_TODECK)
 e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
 e5:SetCode(EVENT_PHASE+PHASE_END)
 e5:SetRange(LOCATION_MZONE)
 e5:SetCountLimit(1)
 e5:SetOperation(function(e) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end end)
 c:RegisterEffect(e5)
end
s.listed_names={800000383,800000384,800000385,800000379}
s.listed_series={0x9008}
function s.contactfil(tp)
 return Duel.GetMatchingGroup(Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_MZONE,0,nil)
end
function s.contactop(g,tp,c)
 Duel.ConfirmCards(1-tp,g)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL)
end
function s.splimit(e,se,sp,st) return not e:GetHandler():IsLocation(LOCATION_EXTRA) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
 local tc=Duel.GetOperatedGroup():GetFirst()
 if not tc or not tc:IsMonster() then return end
 Duel.ConfirmCards(1-tp,tc)
 if tc:IsAttribute(ATTRIBUTE_WATER) then
  Duel.Destroy(Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_SZONE|LOCATION_FZONE,nil),REASON_EFFECT)
 end
 if tc:IsAttribute(ATTRIBUTE_EARTH) then
  Duel.SendtoDeck(Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 end
 if tc:IsAttribute(ATTRIBUTE_FIRE) then
  Duel.Destroy(Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil),REASON_EFFECT)
 end
 if tc:IsAttribute(ATTRIBUTE_WIND) and c:IsRelateToEffect(e) and c:IsFaceup() then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_IMMUNE_EFFECT)
  e1:SetValue(function(e,re) return re:GetOwner()~=e:GetOwner() end)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  c:RegisterEffect(e1)
 end
 if tc:IsAttribute(ATTRIBUTE_LIGHT) then
  local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
  for sc in aux.Next(g) do
   local e1=Effect.CreateEffect(c)
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetCode(EFFECT_DISABLE)
   e1:SetReset(RESETS_STANDARD_PHASE_END)
   sc:RegisterEffect(e1)
   local e2=e1:Clone()
   e2:SetCode(EFFECT_DISABLE_EFFECT)
   sc:RegisterEffect(e2)
  end
 end
 if tc:IsAttribute(ATTRIBUTE_DARK) and c:IsRelateToEffect(e) and c:IsFaceup() then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  c:RegisterEffect(e1)
 end
end
