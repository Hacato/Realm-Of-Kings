-- SAO Victory Leading Sword Yuuki - ALO
local s,id=GetID()
s.listed_series={0x999}
s.counter_list={0x1994}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(Card.IsSetCard,0x999),1,1)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_ATKCHANGE)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e:SetCountLimit(1)
 e:SetCondition(s.battlecon)
 e:SetCost(s.cost)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_BATTLE_DESTROYING)
 e1:SetOperation(function(e) e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_BATTLE,0,1) end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_DRAW)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_PHASE|PHASE_BATTLE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,id)
 e2:SetCondition(function(e) return e:GetHandler():GetFlagEffect(id)>0 end)
 e2:SetTarget(s.endtarget)
 e2:SetOperation(s.endop)
 c:RegisterEffect(e2)
end
function s.battlecon(e,tp)
 local c=e:GetHandler()
 local bc=c:GetBattleTarget()
 return bc and bc:IsControler(1-tp) and bc:IsFaceup() and bc:GetAttack()>0
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,0x1994,1,REASON_COST) end
 Duel.RemoveCounter(tp,1,0,0x1994,1,REASON_COST)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 local bc=c:GetBattleTarget()
 if not c:IsRelateToBattle() or not bc or not bc:IsRelateToBattle() or not bc:IsFaceup() or bc:IsImmuneToEffect(e) then return end
 local old=bc:GetAttack()
 if old<=0 then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(-math.floor(old/2))
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE)
 bc:RegisterEffect(e1)
 local lost=old-bc:GetAttack()
 if lost<=0 or not c:IsFaceup() then return end
 local e2=e1:Clone()
 e2:SetValue(lost)
 c:RegisterEffect(e2)
end
function s.summon(c,e,tp)
 return c:IsSetCard(0x999) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.endtarget(e,tp,eg,ep,ev,re,r,rp,chk)
 local a=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.summon,tp,LOCATION_HAND,0,1,nil,e,tp)
 local b=Duel.IsPlayerCanDraw(tp,1)
 if chk==0 then return a or b end
 local o=a and b and Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3)) or (a and 0 or 1)
 e:SetLabel(o)
 if o==0 then Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
 else Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end
end
function s.endop(e,tp)
 if e:GetLabel()==0 then
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  Duel.SpecialSummon(Duel.SelectMatchingCard(tp,s.summon,tp,LOCATION_HAND,0,1,1,nil,e,tp),0,tp,tp,false,false,POS_FACEUP)
 else Duel.Draw(tp,1,REASON_EFFECT) end
end
