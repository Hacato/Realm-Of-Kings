--Red-Eyes Skull Dice
local s,id=GetID()
local SET=0x3b
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_DICE|CATEGORY_ATKCHANGE|CATEGORY_DEFCHANGE)
 e:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
 e:SetHintTiming(TIMING_DAMAGE_STEP)
 e:SetCondition(aux.StatChangeDamageStepCondition)
 e:SetCountLimit(1,id)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.settg)
 e2:SetOperation(s.setop)
 c:RegisterEffect(e2)
end
s.roll_dice=true
s.listed_series={SET}
s.listed_names={210852428}
function s.filter(c) return c:IsFaceup() and not c:IsSetCard(SET) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
end
function s.op(e,tp)
 local d=Duel.TossDice(tp,1)
 for tc in Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil):Iter() do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(-500*d)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  tc:RegisterEffect(e1)
  if not tc:IsType(TYPE_LINK) then local e2=e1:Clone();e2:SetCode(EFFECT_UPDATE_DEFENSE);tc:RegisterEffect(e2) end
 end
end
function s.setfilter(c,tp) return c:IsCode(210852428) and c:IsSSetable(false,tp) end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil,tp) end
end
function s.setop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
 local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil,tp)
 if #g>0 then Duel.SSet(tp,g) end
end
