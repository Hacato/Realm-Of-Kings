--Legendary Greater Fiend
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_FIEND),2,2)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_ATKCHANGE)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_PHASE|PHASE_STANDBY)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetOperation(s.atkop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DRAW)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,id)
 e2:SetCondition(function(e) local c=e:GetHandler() return c:GetAttack()~=c:GetBaseAttack() end)
 e2:SetTarget(s.drtg)
 e2:SetOperation(s.drop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_TO_GRAVE)
 e3:SetCountLimit(1,{id,1})
 e3:SetCondition(function(e) return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) end)
 e3:SetTarget(s.thtg)
 e3:SetOperation(s.thop)
 c:RegisterEffect(e3)
end
function s.atkop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and c:IsFaceup() then
  c:UpdateAttack(700,RESET_EVENT|RESETS_STANDARD_DISABLE)
 end
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local h=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
 if chk==0 then return h<3 and Duel.IsPlayerCanDraw(tp,3-h) end
 Duel.SetTargetPlayer(tp)
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,3-h)
end
function s.drop(e,tp)
 local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
 local h=Duel.GetFieldGroupCount(p,LOCATION_HAND,0)
 if h<3 then Duel.Draw(p,3-h,REASON_EFFECT) end
 -- 'also': lock applies even if a chained draw raised the hand count.
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return not c:IsRace(RACE_FIEND) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
function s.thfilter(c)
 return c:IsMonster() and c:IsRace(RACE_FIEND) and c:IsLevel(8) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
