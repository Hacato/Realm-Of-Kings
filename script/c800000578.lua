local s,id=GetID()
local ECC=55273560
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,CARD_ALBAZ,s.mat)
 s.material={CARD_ALBAZ,ECC}
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetOperation(s.flag)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCondition(s.cond)
 e1:SetValue(1500)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetValue(aux.tgoval)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_DAMAGE)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e3:SetCode(EVENT_BATTLE_DESTROYING)
 e3:SetCondition(s.dcon)
 e3:SetTarget(s.dtg)
 e3:SetOperation(s.dop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_TO_GRAVE)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCountLimit(1,id)
 e4:SetCondition(s.gcon)
 e4:SetTarget(s.gtg)
 e4:SetOperation(s.gop)
 c:RegisterEffect(e4)
 local e5=e4:Clone()
 e5:SetCode(EVENT_REMOVE)
 c:RegisterEffect(e5)
end
s.listed_names={CARD_ALBAZ,ECC}
s.listed_series={SET_BRANDED,SET_ECCLESIA}
function s.mat(c) return c:IsCode(ECC) or c:IsSummonLocation(LOCATION_EXTRA) and c:IsSummonType(SUMMON_TYPE_SPECIAL) end
function s.flag(e)
 local c=e:GetHandler()
 if c:IsSummonType(SUMMON_TYPE_FUSION) and c:GetMaterial():IsExists(Card.IsCode,1,nil,ECC) then
  c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
 end
end
function s.cond(e) return e:GetHandler():HasFlagEffect(id) end
function s.dcon(e) local bc=e:GetHandler():GetBattleTarget() return bc and bc:IsLocation(LOCATION_GRAVE) end
function s.dtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local n=math.max(0,e:GetHandler():GetBattleTarget():GetBaseAttack())
 e:SetLabel(n)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,n)
end
function s.dop(e,tp) Duel.Damage(1-tp,e:GetLabel(),REASON_EFFECT) end
function s.gcon(e) return e:GetHandler():IsReason(REASON_EFFECT) end
function s.search(c) return c:IsSpellTrap() and c:IsSetCard(SET_BRANDED) and c:IsAbleToHand() end
function s.gtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.gop(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
