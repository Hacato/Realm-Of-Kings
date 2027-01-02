--Maximum Flare Fusion
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local CHEM=0x1a05
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 local e=Fusion.CreateSummonEff{handler=c,fusfilter=s.fusfilter,matfilter=s.matfilter,extrafil=s.fextra,extratg=s.extratg,desc=aux.Stringid(id,0)}
 e:SetCountLimit(1,id)
 e:SetCondition(s.fcon)
 e:SetCost(s.usecost)
 e:SetOperation(s.fusionop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_LEAVE_FIELD_P)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetOperation(s.mark)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_TOHAND)
 e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e3:SetRange(LOCATION_GRAVE)
 e3:SetCode(EVENT_LEAVE_FIELD)
 e3:SetProperty(EFFECT_FLAG_DELAY,EFFECT_FLAG2_CHECK_SIMULTANEOUS)
 e3:SetCountLimit(1,{id,1})
 e3:SetCondition(s.reccon)
 e3:SetTarget(s.rectg)
 e3:SetOperation(s.recop)
 c:RegisterEffect(e3)
end
s.listed_series={CHEM,SET_FUSION}
function s.fusfilter(c) return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsType(TYPE_FUSION) end
function s.matfilter(c,e,tp) return c:IsControler(tp) and c:IsLocation(LOCATION_HAND|LOCATION_MZONE) and c:IsAbleToGrave() end
function s.key(c,tp) return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsLevelAbove(7) and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(RACE_PYRO) end
function s.deckfilter(c) return c:IsMonster() and c:IsSetCard(CHEM) and c:IsAbleToGrave() end
function s.check(tp,sg,fc)
 if not sg:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then return true end
 -- Reject even externally supplied non-Chemicalize Deck materials.
 return sg:IsExists(s.key,1,nil,tp) and not sg:IsExists(function(c) return c:IsLocation(LOCATION_DECK) and (not c:IsControler(tp) or not c:IsSetCard(CHEM)) end,1,nil)
end
function s.fextra(e,tp,mg)
 if mg and mg:IsExists(s.key,1,nil,tp) then return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(s.deckfilter),tp,LOCATION_DECK,0,nil),s.check end
 return nil,s.check
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.params() return {fusfilter=s.fusfilter,matfilter=s.matfilter,extrafil=s.fextra} end
function s.fcon(e,tp) return Duel.GetFlagEffect(tp,id)==0 end
function s.usecost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
 Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
end
function s.lock(e,tp)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetDescription(aux.Stringid(id,2))
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return c:IsLocation(LOCATION_EXTRA) and not (c:IsType(TYPE_FUSION) and c:IsAttribute(ATTRIBUTE_FIRE)) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
 aux.addTempLizardCheck(e:GetHandler(),tp,function(e,c) return not (c:IsOriginalType(TYPE_FUSION) and c:IsOriginalAttribute(ATTRIBUTE_FIRE)) end)
end
function s.fusionop(e,tp,eg,ep,ev,re,r,rp)
 Fusion.SummonEffOP(s.params())(e,tp,eg,ep,ev,re,r,rp)
 s.lock(e,tp)
end
-- Explicitly supported Icelyn Hyper copy operation, not arbitrary spell copying.
-- Same native fusion selection, actual material check, turn lock, and shared use count.
function s.can_copy(e,tp,eg,ep,ev,re,r,rp)
 return Duel.GetFlagEffect(tp,id)==0 and Fusion.SummonEffTG(s.params())(e,tp,eg,ep,ev,re,r,rp,0)
end
function s.copy_fusion(e,tp,eg,ep,ev,re,r,rp)
 if not s.can_copy(e,tp,eg,ep,ev,re,r,rp) then return end
 Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
 s.fusionop(e,tp,eg,ep,ev,re,r,rp)
end
function s.mark(e,tp,eg)
 if eg:IsExists(function(c) return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsType(TYPE_FUSION) end,1,nil) then
  e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
 end
end
function s.left(c,tp) return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp) and c:IsPreviousPosition(POS_FACEUP) and (c:GetPreviousAttributeOnField()&ATTRIBUTE_FIRE)~=0 and (c:GetPreviousTypeOnField()&TYPE_FUSION)~=0 end
function s.reccon(e,tp,eg)
 local c=e:GetHandler();return c:GetFlagEffect(id)>0 and not eg:IsContains(c) and eg:IsExists(s.left,1,nil,tp)
end
function s.recfilter(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(R) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsAbleToHand() end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToHand() and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.recfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,c) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.recop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsAbleToHand() or not aux.NecroValleyFilter(aux.TRUE)(c) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.recfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,c):GetFirst()
 if tc then Duel.SendtoHand(Group.FromCards(c,tc),nil,REASON_EFFECT) end
end
