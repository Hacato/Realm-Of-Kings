--Suu the Lil Slime
local s,id=GetID()
function s.initial_effect(c)
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,function(c) return not c:IsType(TYPE_LINK) or c:IsRace(RACE_AQUA) end)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2)
end
s.listed_names={50000385}
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return c:IsType(TYPE_LINK) and not c:IsRace(RACE_AQUA) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
function s.count(tp)
 local ft=math.max(0,Duel.GetLocationCount(tp,LOCATION_MZONE))
 if not Duel.IsPlayerCanSpecialSummonMonster(tp,50000385,0,TYPES_TOKEN,0,1500,1,RACE_AQUA,ATTRIBUTE_WATER,POS_FACEUP_ATTACK) then return 0 end
 while ft>0 and not Duel.IsPlayerCanSpecialSummonCount(tp,ft) do ft=ft-1 end
 return ft
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local ct=s.count(tp)
 if chk==0 then return ct>0 end
 Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,ct,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,ct,tp,0)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local ct=s.count(tp)
 for i=1,ct do
  local tc=Duel.CreateToken(tp,50000385)
  Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK)
 end
 Duel.SpecialSummonComplete()
end
