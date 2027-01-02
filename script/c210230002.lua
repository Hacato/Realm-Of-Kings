--Pitch-Blackwinged Dragon
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
 --Snapshot qualifying materials before their properties change when they leave the field.
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e0:SetCode(EFFECT_MATERIAL_CHECK)
 e0:SetValue(s.matcheck)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DAMAGE)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetCountLimit(1,id)
 e1:SetLabelObject(e0)
 e1:SetCondition(function(e) return e:GetHandler():IsSynchroSummoned() end)
 e1:SetOperation(s.atkop)
 c:RegisterEffect(e1)
 --No battle or effect damage to controller while Black-Winged Dragon is in the GY.
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetCode(EFFECT_CHANGE_DAMAGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e2:SetTargetRange(1,0)
 e2:SetCondition(s.damcon)
 e2:SetValue(0)
 c:RegisterEffect(e2)
 local e2b=e2:Clone()
 e2b:SetCode(EFFECT_NO_EFFECT_DAMAGE)
 c:RegisterEffect(e2b)
 local e2c=e2:Clone()
 e2c:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
 e2c:SetValue(1)
 c:RegisterEffect(e2c)
 --Once per chain for each face-up copy; uses its own current ATK to determine selectable multiples.
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DISABLE)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1,0,EFFECT_COUNT_CODE_CHAIN)
 e3:SetTarget(s.target)
 e3:SetOperation(s.operation)
 c:RegisterEffect(e3)
end
s.listed_names={9012916}
s.listed_series={SET_BLACKWING}
function s.atkfilter(c,sc,tp)
 return c:IsCode(9012916) or (c:IsSetCard(SET_BLACKWING,sc,SUMMON_TYPE_SYNCHRO|MATERIAL_SYNCHRO,tp) and c:IsType(TYPE_SYNCHRO,sc,SUMMON_TYPE_SYNCHRO|MATERIAL_SYNCHRO,tp))
end
function s.matcheck(e,c)
 local g=c:GetMaterial()
 e:SetLabel(g and g:IsExists(s.atkfilter,1,nil,c,c:GetControler()) and 1 or 0)
end
function s.synfilter(c)
 return c:IsType(TYPE_SYNCHRO) and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup())
end
function s.atkop(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 local g=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil)
 local atk=g:GetClassCount(Card.GetCode)*700
 if atk<=0 then return end
 local gained=c:UpdateAttack(atk,RESET_EVENT|RESETS_STANDARD_DISABLE)
 if gained>0 and e:GetLabelObject():GetLabel()==1 then
  Duel.Damage(tp,gained//2,REASON_EFFECT,true)
  Duel.Damage(1-tp,gained//2,REASON_EFFECT,true)
  Duel.RDComplete()
 end
end
function s.damcon(e)
 return Duel.IsExistingMatchingCard(Card.IsCode,e:GetHandlerPlayer(),LOCATION_GRAVE,LOCATION_GRAVE,1,nil,9012916)
end
function s.filter(c)
 return c:IsFaceup() and c:GetAttack()>0
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(s.filter,tp,0,LOCATION_MZONE,nil)
 if chk==0 then return c:IsFaceup() and c:GetAttack()>=700 and #g>0 end
 local choices={}
 for i=1,c:GetAttack()//700 do choices[i]=i*700 end
 local val=Duel.AnnounceNumber(tp,table.unpack(choices))
 e:SetLabel(val)
 Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,g,#g,0,-val)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 local val=e:GetLabel()
 if val<=0 or not c:IsFaceup() or not c:IsRelateToEffect(e) or c:GetAttack()<val then return end
 if c:UpdateAttack(-val,RESET_EVENT|RESETS_STANDARD)~=-val then return end
 local g=Duel.GetMatchingGroup(s.filter,tp,0,LOCATION_MZONE,nil)
 local zg=Group.CreateGroup()
 for tc in g:Iter() do
  if not tc:IsImmuneToEffect(e) and tc:UpdateAttack(-val,RESET_EVENT|RESETS_STANDARD,c)<0 and tc:GetAttack()==0 then
   zg:AddCard(tc)
  end
 end
 if #zg>0 then
  Duel.BreakEffect()
  for tc in zg:Iter() do tc:NegateEffects(c) end
 end
end
