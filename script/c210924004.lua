--Silent Mage
local s,id=GetID()
Duel.LoadScript('legacy-silent-text.lua')
s.listed_series={SET_SILENT_SWORDSMAN,SET_SILENT_MAGICIAN}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_TOGRAVE)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCode(EVENT_SUMMON_SUCCESS)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_CHAINING)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1)
 e2:SetCondition(s.effcon)
 e2:SetTarget(s.efftg)
 e2:SetOperation(s.effop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_TOHAND)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e3:SetCode(EVENT_DESTROYED)
 e3:SetCondition(s.thcon)
 e3:SetTarget(s.thtg)
 e3:SetOperation(s.thop)
 c:RegisterEffect(e3)
end
function s.cfilter(c) return SilentArchiveText.Spell(c) and (c:IsAbleToHand() or c:IsAbleToGrave()) end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_DECK,0,1,nil) end
 if Duel.IsExistingMatchingCard(function(c) return SilentArchiveText.Spell(c) and c:IsAbleToHand() end,tp,LOCATION_DECK,0,1,nil) then Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK) end
 if Duel.IsExistingMatchingCard(function(c) return SilentArchiveText.Spell(c) and c:IsAbleToGrave() end,tp,LOCATION_DECK,0,1,nil) then Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK) end
end
function s.operation(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
 aux.ToHandOrElse(tc,tp,nil,nil,aux.Stringid(id,0))
end
function s.effcon(e,tp,eg,ep,ev,re) return re:IsSpellEffect() end
function s.filter(c,tp)
 if not SilentArchiveText.Spell(c) then return false end
 if not c:IsFieldSpell() and Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return false end
 local te=c:CheckActivateEffect(false,false,false)
 return te~=nil
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil,tp) end
end
-- Native copy procedure mirrors official Double Spell. This is not a new Spell activation/chain link.
function s.effop(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
 local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
 if not tc then return end
 local te=tc:CheckActivateEffect(false,false,false)
 if not te then return end
 local keep=tc:IsType(TYPE_FIELD|TYPE_EQUIP|TYPE_CONTINUOUS) or tc:IsHasEffect(EFFECT_REMAIN_FIELD)
 if tc:IsFieldSpell() then
  if not Duel.PlaceFieldSpell(tc,tp) then return end
 elseif not Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then return end
 local tg,co,op=te:GetTarget(),te:GetCost(),te:GetOperation()
 local prop1,prop2=e:GetProperty()
 e:SetProperty(te:GetProperty())
 Duel.ClearTargetCard()
 tc:CreateEffectRelation(te)
 if co then co(te,tp,eg,ep,ev,re,r,rp,1) end
 if tg then tg(te,tp,eg,ep,ev,re,r,rp,1) end
 local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
 if g then for sc in aux.Next(g) do sc:CreateEffectRelation(te) end end
 Duel.BreakEffect()
 if op then op(te,tp,eg,ep,ev,re,r,rp) end
 if g then for sc in aux.Next(g) do sc:ReleaseEffectRelation(te) end end
 tc:ReleaseEffectRelation(te)
 e:SetProperty(prop1,prop2)
 if not keep and tc:IsLocation(LOCATION_SZONE) and tc:IsControler(tp) then Duel.SendtoGrave(tc,REASON_RULE) end
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return c:IsReason(REASON_BATTLE) or (c:IsReason(REASON_EFFECT) and rp~=c:GetOwner() and c:IsPreviousControler(c:GetOwner()))
end
function s.thfilter(c) return SilentArchiveText.Spell(c) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE|LOCATION_REMOVED) and chkc:IsControler(tp) and s.thfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.thop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc:IsRelateToEffect(e) then Duel.SendtoHand(tc,nil,REASON_EFFECT) end
end
