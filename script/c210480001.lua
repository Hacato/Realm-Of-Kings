--Destiny HERO - Double Dasher
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,s.matfilter,aux.FilterBoolFunctionEx(Card.IsSetCard,SET_HERO))
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_DRAW|CATEGORY_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_BATTLE_DESTROYING)
 e1:SetCondition(aux.bdocon)
 e1:SetTarget(s.drtg)
 e1:SetOperation(s.drop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_ATKCHANGE)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_DAMAGE_STEP_END)
 e2:SetCondition(s.atcon)
 e2:SetCost(s.atcost)
 e2:SetOperation(s.atop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,3))
 e3:SetCategory(CATEGORY_POSITION)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e3:SetCode(EVENT_DESTROYED)
 e3:SetCondition(function(e) return e:GetHandler():IsReason(REASON_EFFECT|REASON_BATTLE) end)
 e3:SetTarget(s.postg)
 e3:SetOperation(s.posop)
 c:RegisterEffect(e3)
end
s.listed_series={SET_HERO,SET_DESTINY_HERO}
s.material_setcode={SET_HERO,SET_DESTINY_HERO}
function s.matfilter(c,fc,sumtype,tp)
 return c:IsSetCard(SET_DESTINY_HERO,fc,sumtype,tp) and c:IsLevelAbove(6)
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.drop(e,tp)
 if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
 local tc=Duel.GetOperatedGroup():GetFirst()
 if tc and tc:IsLocation(LOCATION_HAND) and tc:IsControler(tp) and tc:IsMonster() and tc:IsSetCard(SET_HERO)
  and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
  and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.ConfirmCards(1-tp,tc)
  Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
 end
end
function s.atcon(e)
 local c=e:GetHandler()
 return Duel.GetAttacker()==c and c:CanChainAttack(0,true)
end
function s.atcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckReleaseGroupCost(tp,nil,1,false,nil,e:GetHandler()) end
 local g=Duel.SelectReleaseGroupCost(tp,nil,1,1,false,nil,e:GetHandler())
 Duel.Release(g,REASON_COST)
end
function s.atop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToBattle() or not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 c:UpdateAttack(1000,RESET_EVENT|RESETS_STANDARD_DISABLE)
 Duel.ChainAttack()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_BATTLE|PHASE_DAMAGE_CAL)
 c:RegisterEffect(e1)
end
function s.posfilter(c) return c:IsFaceup() and c:IsCanTurnSet() end
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.posfilter,tp,0,LOCATION_MZONE,nil)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_POSITION,g,#g,0,0)
end
function s.posop(e,tp)
 local g=Duel.GetMatchingGroup(s.posfilter,tp,0,LOCATION_MZONE,nil)
 if #g>0 then Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE) end
end
